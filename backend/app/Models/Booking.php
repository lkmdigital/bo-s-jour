<?php

namespace App\Models;

use App\Enums\BookingStatus;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Booking extends Model
{
    use HasFactory;

    // Jeton d'accès public : jamais exposé dans les listes (hôte, admin…) ; rendu
    // visible explicitement à la création et à la consultation par jeton/propriétaire.
    protected $hidden = ['access_token'];

    /** Qui change le statut (connu de BookingService) — le parrainage distingue l'annulation du voyageur de celle de l'hôte. Pas une colonne. */
    public ?int $referralActorId = null;

    protected static function booted(): void
    {
        static::creating(function (Booking $booking) {
            if (empty($booking->access_token)) {
                $booking->access_token = self::generateAccessToken();
            }
        });

        // Annulation : la part du partenaire suit l'argent du voyageur, quel que soit le chemin. Jamais bloquant.
        static::updated(function (Booking $booking) {
            if (!$booking->wasChanged('status') || $booking->status !== \App\Enums\BookingStatus::Cancelled) {
                return;
            }
            try {
                $actor = $booking->referralActorId ?? request()->user()?->id;
                app(\App\Services\CommissionPayoutService::class)->onBookingCancelled($booking, $actor ? (int) $actor : null);
            } catch (\Throwable $e) {
                \Illuminate\Support\Facades\Log::error('Annulation : part du partenaire non mise à jour', ['booking_id' => $booking->id, 'error' => $e->getMessage()]);
            }
        });

        // Parrainage ambassadeur : la remise de bienvenue et les points de 1re réservation suivent le statut, quel que soit le chemin
        // (paiement, confirmation manuelle, annulation du voyageur, de l'hôte ou expiration automatique). Jamais bloquant.
        static::updated(function (Booking $booking) {
            if (!$booking->wasChanged('status')) {
                return;
            }
            $original = $booking->getOriginal('status');
            $from = $original instanceof \App\Enums\BookingStatus ? $original : \App\Enums\BookingStatus::tryFrom((string) $original);
            $to = $booking->status;

            app(\App\Services\PartnerReferralService::class)->safely(function ($service) use ($booking, $from, $to) {
                if ($to === \App\Enums\BookingStatus::Confirmed) {
                    $service->onBookingConfirmed($booking);
                } elseif ($to === \App\Enums\BookingStatus::Cancelled && $from) {
                    $service->onBookingCancelled($booking, $from, $booking->referralActorId ?? request()->user()?->id);
                }
            });
        });
    }

    /** Le partenaire ne reçoit pas le code d'arrivée avant de l'avoir saisi : voir BookingCodeVisibility. */
    public function toArray(): array
    {
        $data = parent::toArray();
        if (!empty($data['confirmation_code']) && \App\Support\Security\BookingCodeVisibility::hiddenFrom(auth()->user(), $this)) {
            $data['confirmation_code'] = null;
        }

        return $data;
    }

    public static function generateAccessToken(): string
    {
        do {
            $token = \Illuminate\Support\Str::random(48);
        } while (self::where('access_token', $token)->exists());

        return $token;
    }

    /**
     * Retrouve une réservation depuis la référence d'un lien : un jeton (accès
     * public possible) ou un id numérique (réservé aux appelants connectés,
     * les droits fins restant vérifiés par l'appelant).
     */
    public static function findByRef(string $ref, $user = null, array $with = []): ?self
    {
        // Le bouton « Payer » du modèle WhatsApp peut laisser le texte « {{1}} » devant le jeton (constaté en production le 2026-11-11) :
        // on le retire, comme le font déjà les liens du site, pour que ces liens restent valables.
        $ref = trim(preg_replace('/\{\{\s*\d+\s*\}\}/', '', rawurldecode(rawurldecode($ref))));

        if (ctype_digit($ref)) {
            return $user ? self::with($with)->find((int) $ref) : null;
        }

        return self::with($with)->where('access_token', $ref)->first();
    }

    protected $fillable = [
        'user_id',
        'accommodation_id',
        'room_id',
        'rooms_quantity',
        'assigned_room_number',
        'promotion_id',
        'check_in',
        'check_out',
        'guests',
        'children',
        'estimated_arrival_time',
        'extra_breakfast_quantity',
        'extra_breakfast_unit_price',
        'extra_breakfast_total',
        'breakfast_menu_selection',
        'total_price',
        'base_price',
        'deposit_amount',
        'payment_type',
        'amount_paid',
        'status',
        'was_modified',
        'payment_status',
        'confirmation_code',
        'booking_number',
        'checked_in_at',
        'is_non_refundable',
        'cancellation_policy_hours_snapshot',
        'special_requests',
        'booked_for_third_party',
        'traveler_name',
        'traveler_phone',
        'traveler_email',
        'traveler_type',
        'company_name',
        'company_vat',
        'company_address',
        'company_country',
        'company_city',
        'company_billing_email',
        'company_service',
        'company_project',
        'corporate_owner_id',
        'deferred_payment',
        'residence_country',
        'residence_city',
        'no_show_at',
        'refund_amount',
        'credit_amount',
        'refunded_at',
        'deposit_paid_at',
        'expires_at',
        'review_token',
        'review_link_sent_at',
        'loyalty_voucher_id',
        'partner_referral_id',
        'referral_discount_amount',
        'loyalty_points_awarded_at',
    ];

    protected function casts(): array
    {
        return [
            'check_in'                => 'date',
            'check_out'               => 'date',
            'total_price'             => 'decimal:2',
            'base_price'              => 'decimal:2',
            'rooms_quantity'          => 'integer',
            'extra_breakfast_quantity' => 'integer',
            'extra_breakfast_unit_price' => 'decimal:2',
            'extra_breakfast_total'   => 'decimal:2',
            'breakfast_menu_selection' => 'array',
            'deposit_amount'          => 'decimal:2',
            'amount_paid'             => 'decimal:2',
            'deposit_paid_at'         => 'datetime',
            'expires_at'              => 'datetime',
            'review_link_sent_at'     => 'datetime',
            'loyalty_points_awarded_at' => 'datetime',
            'checked_in_at'           => 'datetime',
            'status'                  => BookingStatus::class,
            'booked_for_third_party'  => 'boolean',
            'deferred_payment'        => 'boolean',
            'was_modified'            => 'boolean',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function accommodation()
    {
        return $this->belongsTo(Accommodation::class);
    }

    public function room()
    {
        return $this->belongsTo(Room::class);
    }

    private const ROOM_CATEGORY_LABELS = [
        'single' => 'Simple', 'double' => 'Double', 'twin' => 'Jumelle (2 lits)',
        'triple' => 'Triple', 'suite' => 'Suite', 'suite_junior' => 'Suite Junior',
        'suite_familiale' => 'Suite Familiale', 'studio' => 'Studio',
        'apartment' => 'Appartement', 'bungalow' => 'Bungalow', 'villa' => 'Villa',
        'pmr' => 'PMR (accessibilité)', 'other' => 'Autre', 'autre' => 'Autre',
    ];

    /**
     * Libellé du type et du nombre de chambres réservées, ex. « 2 × Chambre standard (Double) » —
     * "2 voyageurs" seul ne dit pas si c'est une ou deux chambres (retour client 2026-11-12).
     */
    public function roomsSummary(): ?string
    {
        $room = $this->room;
        if (!$room) {
            return null;
        }

        $quantity = max(1, (int) $this->rooms_quantity);
        $name = trim((string) ($room->name ?: $room->room_number));
        $categoryKey = $room->room_category ?: $room->type;
        $category = $categoryKey ? (self::ROOM_CATEGORY_LABELS[$categoryKey] ?? ucfirst($categoryKey)) : null;

        $label = $name !== '' ? $name : ($category ?? 'Chambre');
        if ($name !== '' && $category && mb_stripos($name, $category) === false) {
            $label .= ' (' . $category . ')';
        }

        return $quantity . ' × ' . $label;
    }

    public function promotion()
    {
        return $this->belongsTo(Promotion::class);
    }

    public function loyaltyVoucher()
    {
        return $this->belongsTo(LoyaltyVoucher::class);
    }

    public function payment()
    {
        return $this->hasOne(Payment::class);
    }

    public function payments()
    {
        return $this->hasMany(Payment::class);
    }

    public function notificationLogs(): HasMany
    {
        return $this->hasMany(NotificationLog::class)->latest();
    }

    public function isPaid()
    {
        return in_array($this->payment_status, ['paid', 'guarantee_paid'], true);
    }

    /**
     * Réservations que l'hôte doit voir (retour client 2026-09-18) : seulement
     * celles menées jusqu'au bout — demandes envoyées en attente de validation,
     * validées (en attente de paiement), confirmées (payées / en cours),
     * terminées — et les annulations de réservations qui avaient été
     * confirmées. Les demandes abandonnées, expirées, refusées ou annulées
     * avant toute confirmation n'ont pas d'intérêt pour lui.
     */
    public function scopeVisibleToHost($query)
    {
        return $query->where(function ($q) {
            $q->whereIn('bookings.status', [
                BookingStatus::AwaitingHostConfirmation->value,
                BookingStatus::Pending->value,
                BookingStatus::Confirmed->value,
                BookingStatus::Completed->value,
            ])->orWhere(function ($c) {
                $c->where('bookings.status', BookingStatus::Cancelled->value)
                    ->whereNotNull('bookings.confirmation_code');
            });
        });
    }

    public function scopePending($query)
    {
        return $query->where('status', BookingStatus::Pending->value);
    }

    public function scopeConfirmed($query)
    {
        return $query->where('status', BookingStatus::Confirmed->value);
    }

    public function scopeCancelled($query)
    {
        return $query->where('status', BookingStatus::Cancelled->value);
    }

    public function remainingBalance(): float
    {
        return max((float) $this->total_price - (float) $this->amount_paid, 0);
    }

    public function hasPaidDeposit(): bool
    {
        if ($this->deposit_amount <= 0) {
            return false;
        }

        return (float) $this->amount_paid >= (float) $this->deposit_amount;
    }

    public function isExpired(): bool
    {
        return $this->expires_at !== null && now()->greaterThan($this->expires_at);
    }

    /** La réservation est-elle non remboursable (aucun remboursement ni avoir en cas d'annulation) ? */
    public function isNonRefundable(): bool
    {
        if (isset($this->is_non_refundable)) {
            return (bool) $this->is_non_refundable;
        }
        $hours = $this->cancellation_policy_hours_snapshot ?? $this->accommodation?->cancellation_policy_hours ?? 48;
        return (int) $hours === 0;
    }

    /** Peut-on modifier gratuitement (au moins 48h avant arrivée) ? */
    public function canModifyFree(): bool
    {
        if ($this->isNonRefundable()) {
            return false;
        }
        $hoursBeforeArrival = $this->check_in ? now()->diffInHours(\Carbon\Carbon::parse($this->check_in), false) : 0;
        $requiredHours = (int) ($this->cancellation_policy_hours_snapshot ?? 48);
        return $hoursBeforeArrival >= $requiredHours;
    }

    public function clientCredits()
    {
        return $this->hasMany(ClientCredit::class, 'source_booking_id');
    }

    public function history(): HasMany
    {
        return $this->hasMany(BookingHistory::class)->latest();
    }

    public function canTransitionTo(BookingStatus $status): bool
    {
        return $this->status->canTransitionTo($status);
    }

    public function scopeCompleted($query)
    {
        return $query->where('status', BookingStatus::Completed->value);
    }

    public function scopeActive($query)
    {
        return $query->whereIn('status', BookingStatus::occupying());
    }

    /**
     * Génère un code de confirmation unique (à présenter au gérant à l'arrivée).
     */
    public static function generateConfirmationCode(): string
    {
        do {
            $code = strtoupper(substr(bin2hex(random_bytes(4)), 0, 8));
        } while (self::where('confirmation_code', $code)->exists());
        return $code;
    }

    /**
     * Génère le numéro de réservation — référence stable et séquentielle
     * (facturation, support, export compta), distincte du confirmation_code
     * (clé aléatoire de vérification à l'arrivée). Format BS-{année}-{séquence
     * 6 chiffres}, remise à 1 chaque nouvelle année — retour client 2026-09-02
     * ("Format recommandé : BS-AAAA-XXXXXX, par exemple BS-2026-0001").
     * Ancien format RES-{année}-{5 chiffres} conservé tel quel sur les
     * réservations déjà numérotées (numéro non modifiable une fois attribué) ;
     * seules les nouvelles réservations reçoivent le nouveau format.
     */
    public static function generateBookingNumber(?\Carbon\Carbon $at = null): string
    {
        $year = ($at ?? now())->format('Y');
        $prefix = "BS-{$year}-";

        do {
            $maxSeq = (int) \Illuminate\Support\Facades\DB::table('bookings')
                ->where('booking_number', 'like', $prefix . '%')
                ->selectRaw("MAX(CAST(SUBSTRING(booking_number, ?) AS UNSIGNED)) as max_seq", [strlen($prefix) + 1])
                ->value('max_seq');

            $sequence = str_pad((string) ($maxSeq + 1), 6, '0', STR_PAD_LEFT);
            $number = $prefix . $sequence;
        } while (self::where('booking_number', $number)->exists());

        return $number;
    }

    public function isCheckedIn(): bool
    {
        return $this->checked_in_at !== null;
    }

    /**
     * Statut de réservation à afficher — retour client 2026-09-02 (Partie 4.4) :
     * "Statuts de réservation proposés à valider : En attente de paiement,
     * Paiement en cours, Confirmée, Modifiée, Annulée, Expirée, No-show,
     * Séjour terminé." Purement un libellé d'affichage calculé à partir des
     * champs déjà en place (status/expires_at/no_show_at + un paiement en
     * cours) — le statut réellement stocké (colonne `status`, 4 valeurs) et
     * toute la logique métier qui en dépend (annulation, remboursement,
     * libération de commission…) ne changent pas. Migrer le stockage vers ce
     * vocabulaire à 8 valeurs casserait cette logique dans toute
     * l'application pour un gain d'affichage seul ; non fait ici sciemment.
     * "Modifiée" n'est pas détecté automatiquement (aucun signal fiable
     * distinct aujourd'hui) — reste "Confirmée"/"En attente…" après une
     * modification de dates/chambre ; l'historique (BookingHistory) montre
     * déjà le détail des changements.
     */
    protected function displayStatusLabel(): Attribute
    {
        return Attribute::get(function () {
            if ($this->status === BookingStatus::Cancelled) {
                return 'Annulée';
            }
            if ($this->no_show_at !== null) {
                return 'No-show';
            }
            if ($this->status === BookingStatus::Completed) {
                return 'Séjour terminé';
            }
            if ($this->status === BookingStatus::AwaitingHostConfirmation) {
                return $this->isExpired() ? 'Expirée' : "En attente de confirmation du partenaire";
            }
            if ($this->status === BookingStatus::Pending) {
                if ($this->isExpired()) {
                    return 'Expirée';
                }
                // payments.status n'a pas de valeur "processing" (enum: pending,
                // completed, failed, cancelled, refunded) — "pending" est le seul
                // état intermédiaire réel.
                $hasPaymentInProgress = $this->relationLoaded('payments')
                    ? $this->payments->contains(fn ($p) => $p->status === 'pending')
                    : $this->payments()->where('status', 'pending')->exists();
                return $hasPaymentInProgress ? 'Paiement en cours' : 'En attente de paiement';
            }
            return 'Confirmée';
        });
    }

    /**
     * Statut de paiement à afficher — mêmes réserves que ci-dessus, calculé à
     * partir de `payment_status` (colonne réellement stockée, inchangée) et
     * du montant remboursé le cas échéant.
     */
    protected function displayPaymentStatusLabel(): Attribute
    {
        return Attribute::get(function () {
            return match ($this->payment_status) {
                'paid' => 'Payé intégralement',
                'guarantee_paid' => 'Payé partiellement',
                'failed' => 'Échoué',
                'refunded' => (float) $this->refund_amount > 0 && (float) $this->refund_amount < (float) $this->amount_paid
                    ? 'Remboursé partiellement'
                    : 'Remboursé intégralement',
                'cancelled' => 'Non payé',
                default => 'Non payé',
            };
        });
    }
}

