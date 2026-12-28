<?php

namespace App\Actions;

use App\Models\Instrument;
use App\Models\MatchPlayer;
use App\Models\Position;
use App\Models\Transaction;
use InvalidArgumentException;

class ExecuteTradeAction
{
    /**
     * Executes a trade order (BUY, SELL, SHORT, COVER) for a player.
     */
    public function execute(
        MatchPlayer $player,
        Instrument $instrument,
        string $type,
        float $quantity,
        float $price
    ): Transaction {
        $type = strtoupper($type);
        if (!in_array($type, ['BUY', 'SELL', 'SHORT', 'COVER'])) {
            throw new InvalidArgumentException("Invalid order type: {$type}");
        }

        if ($quantity <= 0) {
            throw new InvalidArgumentException("Quantity must be greater than zero.");
        }

        $totalCost = $quantity * $price;

        if (in_array($type, ['BUY', 'SHORT']) && $player->current_cash < $totalCost) {
            throw new InvalidArgumentException("Insufficient cash balance for order.");
        }

        $position = Position::firstOrNew([
            'match_player_id' => $player->id,
            'instrument_id' => $instrument->id,
        ]);

        $currentQty = (float) ($position->quantity ?? 0);
        $currentAvgPrice = (float) ($position->average_buy_price ?? 0);

        match ($type) {
            'BUY' => $this->handleBuy($player, $position, $currentQty, $currentAvgPrice, $quantity, $price, $totalCost),
            'SELL' => $this->handleSell($player, $position, $currentQty, $currentAvgPrice, $quantity, $price, $totalCost),
            'SHORT' => $this->handleShort($player, $position, $currentQty, $currentAvgPrice, $quantity, $price, $totalCost),
            'COVER' => $this->handleCover($player, $position, $currentQty, $currentAvgPrice, $quantity, $price, $totalCost),
        };

        $player->save();

        return Transaction::create([
            'match_player_id' => $player->id,
            'instrument_id' => $instrument->id,
            'type' => $type,
            'quantity' => $quantity,
            'price' => $price,
            'fee' => 0.00,
            'turn_number' => $player->match->current_turn ?? 0,
        ]);
    }

    private function handleBuy(MatchPlayer $player, Position $position, float $currentQty, float $currentAvgPrice, float $qty, float $price, float $cost): void
    {
        $newQty = $currentQty + $qty;
        $newAvgPrice = (($currentQty * $currentAvgPrice) + $cost) / $newQty;

        $position->quantity = $newQty;
        $position->average_buy_price = $newAvgPrice;
        $position->save();

        $player->current_cash -= $cost;
    }

    private function handleSell(MatchPlayer $player, Position $position, float $currentQty, float $currentAvgPrice, float $qty, float $price, float $cost): void
    {
        if ($currentQty < $qty) {
            throw new InvalidArgumentException("Cannot sell more shares than currently held.");
        }

        $newQty = $currentQty - $qty;
        if ($newQty <= 0) {
            $position->delete();
        } else {
            $position->quantity = $newQty;
            $position->save();
        }

        $player->current_cash += $cost;
    }

    private function handleShort(MatchPlayer $player, Position $position, float $currentQty, float $currentAvgPrice, float $qty, float $price, float $cost): void
    {
        $newQty = $currentQty - $qty; // Negative quantity represents short
        $newAvgPrice = abs($currentQty) > 0 
            ? ((abs($currentQty) * $currentAvgPrice) + $cost) / abs($newQty)
            : $price;

        $position->quantity = $newQty;
        $position->average_buy_price = $newAvgPrice;
        $position->save();

        $player->current_cash -= $cost;
    }

    private function handleCover(MatchPlayer $player, Position $position, float $currentQty, float $currentAvgPrice, float $qty, float $price, float $cost): void
    {
        if ($currentQty >= 0 || abs($currentQty) < $qty) {
            throw new InvalidArgumentException("Cannot cover more short shares than currently shorted.");
        }

        $newQty = $currentQty + $qty;
        if ($newQty >= 0) {
            $position->delete();
        } else {
            $position->quantity = $newQty;
            $position->save();
        }

        $player->current_cash += $cost;
    }
}
