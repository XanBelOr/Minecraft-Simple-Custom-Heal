# Anything that isn't a player can have its Health written directly, so it heals on the spot:
# Health = min(max health, health + amount). No Instant Health, so undead heal too.
execute store result storage custom_heal:calc max double 0.0001 run attribute @s minecraft:max_health get 10000
execute if data storage custom_heal:calc {max:0.0d} run return fail
data modify storage custom_heal:calc health set from entity @s Health
execute if data storage custom_heal:calc {health:0.0f} run return fail
execute store result storage custom_heal:calc owed double 0.0001 run scoreboard players get #c.amount c.heal
execute store result entity @s Health float 0.0001 run compute default float {type:"min",inputs:[{type:"storage",storage:"custom_heal:calc",path:"max"},{type:"add",inputs:[{type:"storage",storage:"custom_heal:calc",path:"health"},{type:"storage",storage:"custom_heal:calc",path:"owed"}]}]} 10000
