<?php

namespace App\Filament\Resources;

use App\Models\GameMatch;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables;
use Filament\Tables\Table;

class MatchResource extends Resource
{
    protected static ?string $model = GameMatch::class;

    protected static string|\BackedEnum|null $navigationIcon = 'heroicon-o-trophy';

    protected static string|\UnitEnum|null $navigationGroup = 'Game Operations';

    public static function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Forms\Components\Select::make('status')
                    ->options([
                        'MATCHMAKING' => 'MATCHMAKING',
                        'PREPARATION' => 'PREPARATION',
                        'TRADING' => 'TRADING',
                        'COMPLETED' => 'COMPLETED',
                    ])
                    ->required(),
                Forms\Components\TextInput::make('current_turn')
                    ->numeric()
                    ->required(),
                Forms\Components\TextInput::make('max_turns')
                    ->numeric()
                    ->required(),
                Forms\Components\TextInput::make('warmup_steps')
                    ->numeric()
                    ->required(),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('id')->bold()->label('Match UUID')->searchable(),
                Tables\Columns\BadgeColumn::make('status')->colors([
                    'warning' => 'MATCHMAKING',
                    'primary' => 'PREPARATION',
                    'success' => 'TRADING',
                    'secondary' => 'COMPLETED',
                ]),
                Tables\Columns\TextColumn::make('current_turn'),
                Tables\Columns\TextColumn::make('max_turns'),
                Tables\Columns\TextColumn::make('warmup_steps'),
                Tables\Columns\TextColumn::make('created_at')->dateTime(),
            ])
            ->filters([])
            ->actions([
                Tables\Actions\EditAction::make(),
                Tables\Actions\DeleteAction::make(),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => MatchResource\Pages\ListMatches::route('/'),
            'edit' => MatchResource\Pages\EditMatch::route('/{record}/edit'),
        ];
    }
}
