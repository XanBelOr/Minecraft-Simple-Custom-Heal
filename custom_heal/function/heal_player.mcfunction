# Caps the player's max health at (health + what they're owed) until the Instant Health lands, which fills them to it.
# What they're owed this tick adds up in c.actual_heal (HP x 10,000); reset_hp clears it.

# Take off the cap from an earlier heal this tick, so max health reads true.
attribute @s minecraft:max_health modifier remove custom_heal:health_adjuster

# Gather the numbers. Health copies across as a float; the other two come back x 10,000.
data modify storage custom_heal:calc health set from entity @s Health
execute if data storage custom_heal:calc {health:0.0f} run return run scoreboard players set @s c.actual_heal 0
execute store result storage custom_heal:calc max double 0.0001 run attribute @s minecraft:max_health get 10000
execute store result storage custom_heal:calc owed double 0.0001 run scoreboard players get @s c.actual_heal

# The cap as a share of max health, worked out in floats: min(0, (health + owed) / max - 1), back x 10,000,000.
# 0 means the heal fills them up.
execute store result score #c.cap c.heal store result storage custom_heal:calc cap.x double 0.0000001 run compute default float {type:"min",inputs:[0,{type:"sub",left:{type:"div",left:{type:"add",inputs:[{type:"storage",storage:"custom_heal:calc",path:"health"},{type:"storage",storage:"custom_heal:calc",path:"owed"}]},right:{type:"storage",storage:"custom_heal:calc",path:"max"}},right:1}]} 10000000
execute if score #c.cap c.heal matches 0.. run return run function custom_heal:full_heal

# The cap multiplies the finished max health, so other max health modifiers (multipliers too) can't throw it off.
function custom_heal:set_hp with storage custom_heal:calc cap
effect give @s minecraft:instant_health 1 28 true
scoreboard players set @s c.custom_healed 1
advancement revoke @s only custom_heal:reset_heal
