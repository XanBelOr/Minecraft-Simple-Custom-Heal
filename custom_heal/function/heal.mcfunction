# Heals @s by an amount of HP. Decimals are fine:
#   function custom_heal:heal {amount:1.426}
# The amount can also be any number provider, rolled once per heal:
#   function custom_heal:heal {amount:{type:"uniform",min:2,max:4}}
#   function custom_heal:heal {amount:{type:"div",left:{type:"from_int",input:{type:"score",target:"this",score:"my.heal"}},right:10}}

# Commands can only return whole numbers, so the amount comes back as HP x 10,000. Below 0 counts as 0.
$execute store result score #c.amount c.heal run compute default float {type:"max",inputs:[0,$(amount)]} 10000
execute unless entity @s[type=player] run return run function custom_heal:heal_mob
scoreboard players operation @s c.actual_heal += #c.amount c.heal
function custom_heal:heal_player
