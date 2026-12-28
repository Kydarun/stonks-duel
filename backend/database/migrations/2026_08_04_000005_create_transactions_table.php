<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('transactions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('match_player_id')->constrained('match_players')->cascadeOnDelete();
            $table->foreignUuid('instrument_id')->constrained('instruments')->cascadeOnDelete();
            $table->string('type'); // BUY, SELL, SHORT, COVER
            $table->decimal('quantity', 15, 4);
            $table->decimal('price', 15, 4);
            $table->decimal('fee', 10, 2)->default(0.00);
            $table->integer('turn_number');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('transactions');
    }
};
