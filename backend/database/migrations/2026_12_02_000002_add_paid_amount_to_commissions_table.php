<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

// Un reversement partiel ne doit consommer que le montant versé : on retient ce qui a déjà été reversé sur chaque part.
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('commissions', function (Blueprint $table) {
            $table->decimal('paid_amount', 12, 2)->default(0)->after('host_amount');
        });
        DB::table('commissions')->where('status', 'paid')->update(['paid_amount' => DB::raw('host_amount')]);
    }

    public function down(): void
    {
        Schema::table('commissions', function (Blueprint $table) {
            $table->dropColumn('paid_amount');
        });
    }
};
