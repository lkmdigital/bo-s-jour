<?php

namespace App\Support\Security;

use App\Models\Booking;
use App\Models\User;

/**
 * Ce qu'une personne NON identifiée peut voir du compte rattaché à une réservation ouverte avec son jeton.
 *
 * Une réservation sans compte faite avec l'adresse d'une personne déjà inscrite est rattachée à son compte : sans ce filtre,
 * connaître une adresse e-mail suffisait à obtenir le téléphone, l'adresse, la date de naissance, la pièce d'identité et les
 * coordonnées bancaires du titulaire (constaté le 2026-11-26).
 */
final class GuestBookingExposure
{
    /** Délai pendant lequel un compte invité est considéré comme créé par cette réservation-ci. */
    private const CREATED_TOGETHER_SECONDS = 120;

    /** Vrai pour le titulaire, un administrateur ou le partenaire de l'établissement. */
    public static function isTrusted(Booking $booking, ?User $viewer): bool
    {
        if (!$viewer) {
            return false;
        }

        return $viewer->id === $booking->user_id
            || $viewer->isAdmin()
            || ($viewer->isHost() && $booking->accommodation?->host_id === $viewer->hostScopeId());
    }

    /**
     * Remplace le compte par le strict nécessaire. Compte invité créé par cette réservation : ses nom, e-mail et téléphone
     * sont ceux que le visiteur vient de saisir. Tout autre compte : l'adresse e-mail seulement.
     * À appeler juste avant la réponse (la relation n'est plus un modèle ensuite).
     */
    public static function limit(Booking $booking): void
    {
        $user = $booking->user;
        if (!$user) {
            return;
        }

        $createdHere = $user->is_guest && $user->created_at && $booking->created_at
            && abs($user->created_at->diffInSeconds($booking->created_at)) <= self::CREATED_TOGETHER_SECONDS;

        $booking->setRelation('user', collect([
            'id' => $createdHere ? $user->id : null,
            'name' => $createdHere ? $user->name : '',
            'email' => $user->email,
            'phone' => $createdHere ? $user->phone : null,
            'is_guest' => (bool) $user->is_guest,
        ]));
    }
}
