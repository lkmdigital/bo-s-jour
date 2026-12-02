<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Journal de chaque message WhatsApp envoyé (page Ops « WhatsApp ») : modèle utilisé, sort réel (webhook Meta)
// et catégorie facturée. Le numéro n'est gardé que masqué.
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('whatsapp_messages', function (Blueprint $table) {
            $table->id();
            $table->string('wamid', 191)->nullable()->unique();
            $table->string('kind', 16); // template, text
            $table->string('template', 120)->nullable();
            $table->string('recipient', 20)->nullable();
            // accepted (pris par Meta), sent, delivered, read, failed (non livré), rejected (refusé à l'envoi)
            $table->string('status', 16);
            $table->string('error_code', 20)->nullable();
            $table->text('error')->nullable();
            $table->string('pricing_category', 32)->nullable();
            $table->boolean('billable')->nullable();
            $table->string('source', 10)->default('live'); // live, log (reprise des journaux), webhook
            $table->timestamp('sent_at')->nullable();
            $table->timestamp('delivered_at')->nullable();
            $table->timestamp('read_at')->nullable();
            $table->timestamp('failed_at')->nullable();
            $table->timestamps();

            $table->index('sent_at');
            $table->index(['template', 'sent_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('whatsapp_messages');
    }
};
