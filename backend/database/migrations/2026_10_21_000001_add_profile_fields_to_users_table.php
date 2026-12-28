<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('avatar')->default('avatar_bull_runner')->after('email');
            $table->unsignedInteger('coins')->default(2450)->after('avatar');
            $table->unsignedInteger('gems')->default(120)->after('coins');
            $table->unsignedInteger('trophies')->default(1250)->after('gems');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['avatar', 'coins', 'gems', 'trophies']);
        });
    }
};
