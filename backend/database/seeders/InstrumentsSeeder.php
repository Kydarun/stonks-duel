<?php

namespace Database\Seeders;

use App\Models\Instrument;
use Illuminate\Database\Seeder;

class InstrumentsSeeder extends Seeder
{
    public function run(): void
    {
        $instruments = [
            [
                'symbol' => 'BTC/USD',
                'name' => 'Bitcoin',
                'asset_type' => 'Crypto',
                'base_price' => 65000.0000,
                'real_world_equivalent' => 'Bitcoin Spot USD',
            ],
            [
                'symbol' => 'XAU/USD',
                'name' => 'Gold Spot',
                'asset_type' => 'Commodity',
                'base_price' => 2400.0000,
                'real_world_equivalent' => 'Gold Ounce USD',
            ],
            [
                'symbol' => 'GBP/USD',
                'name' => 'British Pound',
                'asset_type' => 'Forex',
                'base_price' => 1.2800,
                'real_world_equivalent' => 'GBP Spot USD',
            ],
            [
                'symbol' => 'PEAR',
                'name' => 'Pear Inc.',
                'asset_type' => 'Stock',
                'base_price' => 185.5000,
                'real_world_equivalent' => 'Apple Inc. (AAPL)',
            ],
        ];

        foreach ($instruments as $data) {
            Instrument::updateOrCreate(['symbol' => $data['symbol']], $data);
        }
    }
}
