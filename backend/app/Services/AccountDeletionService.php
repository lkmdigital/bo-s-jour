<?php

namespace App\Services;

use App\Models\User;
use App\Models\UserActivityLog;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * Suppression d'un compte à la demande de son titulaire (appli mobile, exigence des stores).
 * La base supprime en cascade réservations et établissements : le compte n'est donc jamais effacé,
 * il est anonymisé. Les réservations et paiements restent (pièces comptables).
 */
class AccountDeletionService
{
    /** Données personnelles remises à vide. */
    private const ERASED = [
        'phone', 'avatar', 'google_id', 'microsoft_id', 'oauth_provider', 'date_of_birth', 'bio',
        'address_line1', 'address_line2', 'city', 'postal_code', 'country', 'id_type', 'id_number',
        'id_document_path', 'id_document_recto_path', 'id_document_verso_path', 'proof_of_address_path',
        'business_license_path', 'rccm_document_path', 'tax_document_path', 'first_name', 'last_name',
        'residence_country', 'residence_city', 'nationality', 'company_name', 'company_vat', 'company_rccm',
        'company_tax_number', 'company_unique_id', 'company_sector', 'company_address', 'company_city',
        'company_country', 'company_service', 'company_project', 'company_billing_email', 'gender',
        'profession', 'region', 'commune', 'preferred_accommodation_type', 'average_budget', 'interests',
        'travel_frequency', 'travel_purpose', 'offer_types', 'whatsapp', 'phone_fixed', 'website',
        'facebook_page', 'rccm', 'cnps_number', 'tax_account_number', 'bank_name', 'bank_account_holder',
        'bank_account_number', 'last_login_ip', 'email_otp_code', 'email_otp_expires_at', 'pending_email',
        'two_factor_secret', 'two_factor_recovery_codes', 'two_factor_enabled_at',
    ];

    private const PRIVATE_FILES = [
        'id_document_path', 'id_document_recto_path', 'id_document_verso_path', 'proof_of_address_path',
        'business_license_path', 'rccm_document_path', 'tax_document_path',
    ];

    /** Raison (à montrer au titulaire) qui empêche la suppression immédiate, ou null. */
    public function blockingReason(User $user): ?string
    {
        if ($user->role === 'admin' || $user->hasRole('super_admin') || $user->hasRole('admin') || $user->hasRole('controleur')) {
            return 'Un compte de l\'équipe boséjour ne se supprime pas depuis l\'application. Contactez un super administrateur.';
        }

        if ($user->accommodations()->exists()) {
            return 'Votre compte gère des établissements. Écrivez à notre équipe (Aide) pour les retirer, puis supprimer le compte.';
        }

        $hasStay = $user->bookings()
            ->whereIn('status', ['awaiting_host_confirmation', 'pending', 'confirmed'])
            ->whereDate('check_out', '>=', now()->toDateString())
            ->exists();

        if ($hasStay) {
            return 'Vous avez une réservation en cours ou à venir. Annulez-la ou attendez la fin du séjour, puis supprimez votre compte.';
        }

        return null;
    }

    public function delete(User $user, ?string $ip = null): void
    {
        $userId = $user->id;
        $avatar = $user->avatar;
        $privateFiles = array_filter(array_map(fn ($column) => $user->getAttribute($column), self::PRIVATE_FILES));

        DB::transaction(function () use ($user, $userId, $ip) {
            $user->tokens()->delete();
            $user->notifications()->delete();
            $user->favorites()->delete();

            if (Schema::hasTable('sessions')) {
                DB::table('sessions')->where('user_id', $userId)->delete();
            }
            DB::table('password_reset_tokens')->where('email', $user->email)->delete();
            DB::table('host_staff')->where('user_id', $userId)->delete();

            $values = array_fill_keys(
                array_values(array_filter(self::ERASED, fn ($column) => Schema::hasColumn('users', $column))),
                null,
            );

            // forceFill + saveQuietly : aucun crochet ne doit régénérer un code de parrainage ou notifier qui que ce soit.
            $user->forceFill($values + [
                'name' => 'Compte supprimé',
                'email' => "supprime-{$userId}@compte-supprime.invalid",
                'password' => Str::random(48),
                'status' => 'inactive',
                'email_verified_at' => null,
                'two_factor_enabled' => false,
                'notif_email' => false,
                'notif_whatsapp' => false,
                'notif_sms' => false,
                'staff_owner_id' => null,
                'staff_role' => null,
                'staff_permissions' => null,
                'referral_code' => null,
            ])->saveQuietly();

            UserActivityLog::create([
                'user_id' => $userId,
                'action' => 'user.self_deleted',
                'model_type' => User::class,
                'model_id' => $userId,
                'description' => 'Compte supprimé par son titulaire (données personnelles effacées)',
                'ip_address' => $ip,
            ]);
        });

        // Les fichiers ne sont effacés qu'une fois la base à jour.
        foreach ($privateFiles as $path) {
            Storage::disk('local')->delete($path);
            Storage::disk('public')->delete($path);
        }
        if ($avatar && str_contains($avatar, '/storage/')) {
            Storage::disk('public')->delete(Str::after($avatar, '/storage/'));
        }
    }
}
