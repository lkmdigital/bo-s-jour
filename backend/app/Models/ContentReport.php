<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** Message signalé par un utilisateur à l'équipe boséjour. */
class ContentReport extends Model
{
    public const REASONS = [
        'harassment' => 'Harcèlement ou insultes',
        'scam' => 'Tentative d\'arnaque',
        'spam' => 'Publicité ou spam',
        'inappropriate' => 'Contenu inapproprié',
        'other' => 'Autre',
    ];

    protected $fillable = ['reporter_id', 'reported_user_id', 'message_id', 'reason', 'details', 'content'];
}
