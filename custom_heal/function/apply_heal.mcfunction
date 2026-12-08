# The old way, kept so packs built on it still work: set @s c.heal to the HP x 10,000, then run this.
# custom_heal:heal {amount:...} is easier.
scoreboard players operation #c.amount c.heal = @s c.heal
execute unless entity @s[type=player] run return run function custom_heal:heal_mob
scoreboard players operation @s c.actual_heal += #c.amount c.heal
function custom_heal:heal_player
