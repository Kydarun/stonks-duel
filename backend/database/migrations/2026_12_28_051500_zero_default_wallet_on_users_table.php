<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->unsignedInteger('coins')->default(0)->change();
            $table->unsignedInteger('gems')->default(0)->change();
            $table->unsignedInteger('trophies')->default(0)->change();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->unsignedInteger('coins')->default(2450)->change();
            $table->unsignedInteger('gems')->default(120)->change();
            $table->unsignedInteger('trophies')->default(1250)->change();
        });
    }
};
