# Minecraft-Simple-Custom-Heal
Super simple custom heal library for Minecraft datapacks.

# Versions
Works on Minecraft Java **26.3** and the **26.4** snapshots (checked against 26.4 Pre-Release 1).

It uses `/compute` and the float number providers that came with it in 26.3, and 26.3's advancement format (loot conditions name themselves with `"type"` instead of `"condition"`, an advancement's `"player"` takes one condition, and entity predicates use namespaced keys such as `"minecraft:effects"`). So this version doesn't load on 1.21.x. For 1.21.x, use commit `14dd088`.

# How to use
It's really simple!
1. Make sure somewhere in your datapack's load function, you call `custom_heal:load` so the scores can be initialized
2. Run `custom_heal:heal` as the entity being healed, with the amount in HP. Decimals are fine:
   ```mcfunction
   execute as @p run function custom_heal:heal {amount:1.426}
   ```

And that's it! The amount can also be any number provider, rolled once per heal:
```mcfunction
# 2 to 4 HP, at random
function custom_heal:heal {amount:{type:"uniform",min:2,max:4}}
# a tenth of the healed entity's my.heal score
function custom_heal:heal {amount:{type:"div",left:{type:"from_int",input:{type:"score",target:"this",score:"my.heal"}},right:10}}
```
An amount below 0 heals nothing.

Players and mobs both work. Players heal through Instant Health, in the same tick (see below). Anything else has its Health written directly, so it heals on the spot, and undead mobs heal instead of taking damage.

**Tip:** `heal` is a macro, and the game only remembers the last 8 sets of arguments a macro was called with, so a different amount every call means the function is read again every call. If your amount changes a lot, pass a provider that reads it from a score or storage, like the second example: the arguments then stay the same, and the function stays cached.

The old way still works too: set the player's `c.heal` score to the amount scaled by 10,000 (10,000 = 1 HP healed), then call `custom_heal:apply_heal` as them.

# Why?

Minecraft doesn’t natively support custom healing amounts for players, requiring alternative methods to achieve precise healing.

This library leverages a well-established technique: temporarily reducing the player’s max health, applying the Instant Health effect, and then restoring the original max health.

A key improvement over older methods is how it detects when the Instant Health effect is removed. Previously, systems relied on a next-tick delay to safely restore max health, which could occasionally cause minor issues. Instead, this approach uses an advancement-based trigger, allowing the entire process to complete within the same tick—eliminating the need for a ticking command and ensuring fully subtick-accurate healing.

This makes the system lightweight, precise, and efficient.

In 26.3 and up, the math runs in floats inside one `/compute`: health is copied across as it is, and your amount goes straight in. The cap is a "multiply total" modifier, sized as a share of max health, so it stays exact when other modifiers multiply max health. (Older versions capped with an "add" modifier, which those multipliers scaled too: with +50% max health, a 2 HP heal could set max health below the player's health and take HP away instead.)