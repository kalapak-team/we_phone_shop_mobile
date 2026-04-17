<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement("DROP TYPE IF EXISTS user_role CASCADE");

        DB::statement("CREATE TYPE user_role AS ENUM (
            'super_admin',
            'admin',
            'manager',
            'cashier',
            'technician',
            'stock_keeper',
            'delivery',
            'accountant',
            'support',
            'customer'
        )");

        DB::statement("ALTER TABLE users DROP CONSTRAINT IF EXISTS users_role_check");

        DB::statement("ALTER TABLE users ALTER COLUMN role DROP DEFAULT");

        DB::statement("ALTER TABLE users ALTER COLUMN role TYPE user_role USING role::text::user_role");

        DB::statement("ALTER TABLE users ALTER COLUMN role SET DEFAULT 'customer'");
    }

    public function down(): void
    {
        DB::statement("ALTER TABLE users ALTER COLUMN role DROP DEFAULT");

        DB::statement("ALTER TABLE users ALTER COLUMN role TYPE character varying(255) USING role::text");

        DB::statement("ALTER TABLE users ALTER COLUMN role SET DEFAULT 'customer'");

        DB::statement("ALTER TABLE users ADD CONSTRAINT users_role_check CHECK (role IN ('super_admin','admin','manager','cashier','technician','stock_keeper','delivery','accountant','support','customer'))");

        DB::statement("DROP TYPE IF EXISTS user_role");
    }
};
