-- ============================================================================
-- Jokersmod — by WhiteSatan (Steamodded / SMODS)
-- 8 jokers: AntCircle (圆圈正义) + the Seven Deadly Sins (七宗罪)
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Custom sprite atlas for AntCircle
-- ---------------------------------------------------------------------------
SMODS.Atlas {
    key = 'antcircle',
    path = 'antcircle.png',
    px = 71,
    py = 95,
}

-- ---------------------------------------------------------------------------
-- 圆圈正义 / AntCircle ($5)
-- Play 6/8/9/10/Q to grow its sell value (max $15), but it penalizes scoring.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'antcircle',
    loc_txt = {
        name = 'AntCircle',
        text = {
            'Each played {C:attention}6, 8, 9, 10, Q{} gives +1 stack',
            '{C:attention}#1#/10{} stacks. Sell value {C:money}$#2#{}',
            'Each scoring: {C:chips}-#3# Chips{}, {C:mult}-#4# Mult{}',
        },
    },
    config = { extra = { stacks = 0 } },
    rarity = 1,
    cost = 5,
    sell_cost = 5,
    atlas = 'antcircle',
    pos = { x = 0, y = 0 },
    loc_vars = function(self, info_queue, card)
        local stacks = (card and card.ability.extra.stacks) or 0
        return {
            vars = {
                stacks,      -- #1# current stacks
                5 + stacks,  -- #2# current sell value
                5 * stacks,  -- #3# current Chips penalty
                stacks,      -- #4# current Mult penalty
            },
        }
    end,
    calculate = function(self, card, context)
        -- +1 stack when a target card is played.
        if context.individual and context.cardarea == G.play and context.other_card then
            local targets = { [6] = true, [8] = true, [9] = true, [10] = true, [12] = true }
            if targets[context.other_card:get_id()] then
                local stacks = math.min(10, (card.ability.extra.stacks or 0) + 1)
                card.ability.extra.stacks = stacks
                card.sell_cost = 5 + stacks
            end
        end
        -- Scoring penalty (once per hand).
        if context.joker_main then
            local stacks = card.ability.extra.stacks or 0
            if stacks > 0 then
                return {
                    chips = -5 * stacks,
                    mult = -stacks,
                }
            end
        end
    end,
}

-- ---------------------------------------------------------------------------
-- 色欲 / Lust ($5): played Hearts retrigger 3x; other suits give 0 chips.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'lust',
    prefix_config = { atlas = false },
    loc_txt = {
        name = 'Lust',
        text = {
            'Played {C:hearts}Hearts{} are retriggered 3 times',
            'Other suits give {C:chips}0 Chips{}',
        },
    },
    config = { extra = {} },
    rarity = 1,
    cost = 5,
    atlas = 'Joker',
    pos = { x = 0, y = 0 },
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play and context.other_card then
            if context.other_card.base.suit == 'Hearts' then
                return { repetitions = 2, card = context.other_card }
            end
        end
        if context.individual and context.cardarea == G.play and context.other_card then
            local c = context.other_card
            if c.base.suit ~= 'Hearts' then
                local id = c:get_id()
                local base = (id <= 10) and id or (id == 14 and 11 or 10)
                return { chips = -base }
            end
        end
    end,
}

-- ---------------------------------------------------------------------------
-- 贪婪 / Greed ($3): when sold, 75% chance of $10, 25% chance of $0.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'greed',
    prefix_config = { atlas = false },
    loc_txt = {
        name = 'Greed',
        text = {
            'When sold: {C:money}75% $10{} / {C:attention}25% $0{}',
        },
    },
    config = { extra = {} },
    rarity = 1,
    cost = 3,
    atlas = 'Joker',
    pos = { x = 1, y = 0 },
    calculate = function(self, card, context)
        if context.selling_self then
            card.sell_cost = (math.random() < 0.75) and 10 or 0
        end
    end,
}

-- ---------------------------------------------------------------------------
-- 暴怒 / Wrath ($5): 3 charges. While charged: +100 chips, x2 mult.
-- Lose 1 charge at each end of round.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'wrath',
    prefix_config = { atlas = false },
    loc_txt = {
        name = 'Wrath',
        text = {
            '{C:chips}+100 Chips{} and {C:mult}x2 Mult{} while charged',
            '{C:attention}#1#{} charge(s) left',
        },
    },
    config = { extra = { charges = 3 } },
    rarity = 1,
    cost = 5,
    atlas = 'Joker',
    pos = { x = 2, y = 0 },
    loc_vars = function(self, info_queue, card)
        return { vars = { (card and card.ability.extra.charges) or 0 } }
    end,
    calculate = function(self, card, context)
        if context.end_of_round and not context.repetition and not context.individual then
            card.ability.extra.charges = math.max(0, (card.ability.extra.charges or 0) - 1)
        end
        if context.joker_main and (card.ability.extra.charges or 0) > 0 then
            return { chips = 100, x_mult = 2 }
        end
    end,
}

-- ---------------------------------------------------------------------------
-- 暴食 / Gluttony ($1): at end of round, -$2 and +1 stack (if money >= 2).
-- Each stack: +5 chips, +0.1 mult.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'gluttony',
    prefix_config = { atlas = false },
    loc_txt = {
        name = 'Gluttony',
        text = {
            'At end of round: {C:money}-$2{}, +1 stack',
            '{C:chips}+#1# Chips{}, {C:mult}+#2# Mult{} ({C:attention}#3#{} stacks)',
        },
    },
    config = { extra = { stacks = 0 } },
    rarity = 1,
    cost = 1,
    atlas = 'Joker',
    pos = { x = 3, y = 0 },
    loc_vars = function(self, info_queue, card)
        local s = (card and card.ability.extra.stacks) or 0
        return { vars = { 5 * s, 0.1 * s, s } }
    end,
    calculate = function(self, card, context)
        if context.end_of_round and not context.repetition and not context.individual then
            if G.GAME.dollars >= 2 then
                ease_dollars(-2)
                card.ability.extra.stacks = (card.ability.extra.stacks or 0) + 1
            end
        end
        if context.joker_main then
            local s = card.ability.extra.stacks or 0
            if s > 0 then
                return { chips = 5 * s, mult = 0.1 * s }
            end
        end
    end,
}

-- ---------------------------------------------------------------------------
-- 懒惰 / Sloth ($3): 1 Hand and 1 Discard per round; +200 chips, x5 mult.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'sloth',
    prefix_config = { atlas = false },
    loc_txt = {
        name = 'Sloth',
        text = {
            '{C:attention}1 Hand{} and {C:attention}1 Discard{} per round',
            '{C:chips}+200 Chips{}, {C:mult}x5 Mult{}',
        },
    },
    config = { extra = {} },
    rarity = 1,
    cost = 3,
    atlas = 'Joker',
    pos = { x = 4, y = 0 },
    calculate = function(self, card, context)
        if context.setting_blind then
            G.GAME.round_resets.hands = 1
            G.GAME.round_resets.discards = 1
        end
        if context.joker_main then
            return { chips = 200, x_mult = 5 }
        end
    end,
}

-- ---------------------------------------------------------------------------
-- 嫉妒 / Envy ($5): +10 chips, x2 mult. Each played King: -1 chip, -0.01 mult.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'envy',
    prefix_config = { atlas = false },
    loc_txt = {
        name = 'Envy',
        text = {
            '{C:chips}+#1# Chips{}, {C:mult}x#2# Mult{}',
            'Each played {C:attention}King{}: {C:chips}-1 Chip{}, {C:mult}-0.01 Mult{}',
        },
    },
    config = { extra = { kings = 0 } },
    rarity = 1,
    cost = 5,
    atlas = 'Joker',
    pos = { x = 5, y = 0 },
    loc_vars = function(self, info_queue, card)
        local k = (card and card.ability.extra.kings) or 0
        return { vars = { math.max(0, 10 - k), string.format('%.2f', math.max(0.5, 2 - 0.01 * k)) } }
    end,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card then
            if context.other_card:get_id() == 13 then
                card.ability.extra.kings = (card.ability.extra.kings or 0) + 1
            end
        end
        if context.joker_main then
            local k = card.ability.extra.kings or 0
            return {
                chips = math.max(0, 10 - k),
                x_mult = math.max(0.5, 2 - 0.01 * k),
            }
        end
    end,
}

-- ---------------------------------------------------------------------------
-- 傲慢 / Pride ($1): cannot hold consumables; existing ones become money.
-- ---------------------------------------------------------------------------
SMODS.Joker {
    key = 'pride',
    prefix_config = { atlas = false },
    loc_txt = {
        name = 'Pride',
        text = {
            'You cannot hold {C:attention}Consumables{}',
            'Existing consumables become {C:money}money{}',
        },
    },
    config = { extra = {} },
    rarity = 1,
    cost = 1,
    atlas = 'Joker',
    pos = { x = 6, y = 0 },
    calculate = function(self, card, context)
        if context.buying_self or context.setting_blind then
            for i = #G.consumeables.cards, 1, -1 do
                local c = G.consumeables.cards[i]
                ease_dollars(c.sell_cost or 0)
                c:remove()
            end
        end
    end,
}
