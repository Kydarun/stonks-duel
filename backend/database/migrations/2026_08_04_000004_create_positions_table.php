<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('positions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('match_player_id')->constrained('match_players')->cascadeOnDelete();
            $table->foreignUuid('instrument_id')->constrained('instruments')->cascadeOnDelete();
            $table->decimal('quantity', 15, 4);
            $table->decimal('average_buy_price', 15, 4);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('positions');
    }
};
