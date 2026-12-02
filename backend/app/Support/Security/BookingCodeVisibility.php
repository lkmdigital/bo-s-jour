<?php

namespace App\Support\Security;

use App\Models\Booking;
use App\Models\User;

/**
 * Le « code boséjour » prouve que le voyageur est bien arrivé : le partenaire ne le connaît que par lui. Tant que
 * l'arrivée n'est pas enregistrée, il n'apparaît donc nulle part côté partenaire (sinon il pourrait valider seul une
 * arrivée et débloquer son reversement).
 */
final class BookingCodeVisibility
{
    public static function hiddenFrom(?User $viewer, Booking $booking): bool
    {
        if (!$viewer || $viewer->isAdmin() || !($viewer->isHost() || $viewer->isStaff())) {
            return false;
        }

        // Le partenaire qui voyage lui-même garde le code de sa propre réservation.
        return (int) $booking->user_id !== (int) $viewer->id && !$booking->checked_in_at;
    }
}
