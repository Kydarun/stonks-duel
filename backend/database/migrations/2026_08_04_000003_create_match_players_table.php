<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('match_players', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('match_id')->constrained('matches')->cascadeOnDelete();
            $table->foreignUuid('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->boolean('is_ai')->default(false);
            $table->json('drawn_charts')->nullable();
            $table->decimal('current_cash', 15, 2)->default(10000.00);
            $table->decimal('peak_nav', 15, 2)->default(10000.00);
            $table->decimal('roi', 10, 4)->default(0.0000);
            $table->decimal('max_drawdown', 10, 4)->default(0.0000);
            $table->decimal('sharpe', 10, 4)->default(0.0000);
            $table->boolean('is_turn_ready')->default(false);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('match_players');
    }
};
