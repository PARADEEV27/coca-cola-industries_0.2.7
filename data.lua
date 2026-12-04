-- Coca-Cola Industries 0.2.5
-- Recipes are grouped in a dedicated Coca-Cola Industries crafting tab.
-- Test deposits are also spawned near each player's starting position by control.lua.

local function make_item(name, icon, subgroup, order, stack_size)
  return {
    type = "item",
    name = name,
    icon = icon,
    icon_size = 64,
    subgroup = subgroup,
    order = order or ("z[cci]-" .. name),
    stack_size = stack_size or 100
  }
end

data:extend({
  {
    type = "item-group",
    name = "cci-production",
    order = "z[cci]",
    icon = "__coca-cola-industries__/graphics/icons/cola-crate.PNG",
    icon_size = 64,
    inventory_order = "z"
  },
  { type = "item-subgroup", name = "cci-raw", group = "cci-production", order = "a" },
  { type = "item-subgroup", name = "cci-processing", group = "cci-production", order = "b" },
  { type = "item-subgroup", name = "cci-packaging", group = "cci-production", order = "c" },
  { type = "item-subgroup", name = "cci-products", group = "cci-production", order = "d" }
})

data:extend({
  -- Raw materials
  make_item("cci-sugarcane", "__coca-cola-industries__/graphics/icons/sugarcane.PNG", "cci-raw", "a[sugarcane]"),
  make_item("cci-silica-sand", "__coca-cola-industries__/graphics/icons/silica-sand.PNG", "cci-raw", "b[silica-sand]"),

  -- Syrup ingredients
  make_item("cci-sugar", "__coca-cola-industries__/graphics/icons/sugar.PNG", "cci-processing", "a[sugar]"),
  make_item("cci-caramel-colour", "__coca-cola-industries__/graphics/icons/caramel-colour.PNG", "cci-processing", "b[caramel-colour]"),
  make_item("cci-flavour-concentrate", "__base__/graphics/icons/chemical-plant.png", "cci-processing", "c[flavour-concentrate]"),
  make_item("cci-caffeine", "__base__/graphics/icons/solid-fuel.png", "cci-processing", "d[caffeine]"),
  make_item("cci-acid-additive", "__base__/graphics/icons/sulfur.png", "cci-processing", "e[acid-additive]"),

  -- Packaging line
  make_item("cci-empty-can", "__coca-cola-industries__/graphics/icons/cola-can.PNG", "cci-packaging", "a[empty-can]"),
  make_item("cci-red-paint", "__coca-cola-industries__/graphics/icons/caramel-colour.PNG", "cci-packaging", "b[red-paint]"),
  make_item("cci-painted-can", "__coca-cola-industries__/graphics/icons/cola-can.PNG", "cci-packaging", "c[painted-can]"),
  make_item("cci-label", "__coca-cola-industries__/graphics/icons/cola-bottle.PNG", "cci-packaging", "d[label]"),
  make_item("cci-labeled-can", "__coca-cola-industries__/graphics/icons/cola-can.PNG", "cci-packaging", "e[labeled-can]"),

  -- Final products
  make_item("cci-cola-can", "__coca-cola-industries__/graphics/icons/cola-can.PNG", "cci-products", "a[cola-can]"),
  make_item("cci-cola-crate", "__coca-cola-industries__/graphics/icons/cola-crate.PNG", "cci-products", "b[crate]")
})

data:extend({
  {
    type = "fluid",
    name = "cci-cola-syrup",
    icon = "__base__/graphics/icons/fluid/water.png",
    icon_size = 64,
    subgroup = "fluid",
    order = "z[cci]-a[cola-syrup]",
    default_temperature = 25,
    max_temperature = 100,
    heat_capacity = "0.2kJ",
    base_color = {r = 0.20, g = 0.055, b = 0.025},
    flow_color = {r = 0.38, g = 0.12, b = 0.055}
  }
})

-- Custom deposits use cloned vanilla resource prototypes for valid mining graphics.
-- They are also force-spawned beside each player's starting location for testing.
local function clone_resource(source_name, new_name, result_name, map_color, control_frequency)
  local source = data.raw.resource[source_name]
  if not source then error("Coca-Cola Industries: missing base resource " .. source_name) end

  local control = {
    type = "autoplace-control",
    name = new_name,
    richness = true,
    order = "z[cci]-" .. new_name,
    category = "resource"
  }
  data:extend({control})

  local resource = table.deepcopy(source)
  resource.name = new_name
  resource.order = "z[cci]-" .. new_name
  resource.map_color = map_color
  resource.minable = {
    mining_time = 0.5,
    results = {{type = "item", name = result_name, amount = 1}}
  }
  resource.autoplace = table.deepcopy(source.autoplace or {})
  resource.autoplace.control = new_name
  resource.autoplace.default_enabled = true
  resource.autoplace.order = "z[cci]-" .. new_name
  data:extend({resource})
end

clone_resource("iron-ore", "cci-sugarcane-patch", "cci-sugarcane", {r = 0.25, g = 0.65, b = 0.18}, 1)
clone_resource("stone", "cci-silica-sand-deposit", "cci-silica-sand", {r = 0.83, g = 0.77, b = 0.58}, 1)

local recipes = {
  {
    type = "recipe", name = "cci-sugar", subgroup = "cci-processing", order = "a",
    categories = {"crafting"}, enabled = true, energy_required = 2,
    ingredients = {{type = "item", name = "cci-sugarcane", amount = 3}},
    results = {{type = "item", name = "cci-sugar", amount = 1}}
  },
  {
    type = "recipe", name = "cci-caramel-colour", subgroup = "cci-processing", order = "b",
    categories = {"smelting"}, enabled = true, energy_required = 3,
    ingredients = {{type = "item", name = "cci-sugar", amount = 2}},
    results = {{type = "item", name = "cci-caramel-colour", amount = 1}}
  },
  {
    type = "recipe", name = "cci-flavour-concentrate", subgroup = "cci-processing", order = "c",
    categories = {"chemistry"}, enabled = true, energy_required = 4,
    ingredients = {
      {type = "item", name = "plastic-bar", amount = 1},
      {type = "item", name = "coal", amount = 1}
    },
    results = {{type = "item", name = "cci-flavour-concentrate", amount = 1}}
  },
  {
    type = "recipe", name = "cci-caffeine", subgroup = "cci-processing", order = "d",
    categories = {"chemistry"}, enabled = true, energy_required = 3,
    ingredients = {{type = "item", name = "coal", amount = 1}},
    results = {{type = "item", name = "cci-caffeine", amount = 1}}
  },
  {
    type = "recipe", name = "cci-acid-additive", subgroup = "cci-processing", order = "e",
    categories = {"chemistry"}, enabled = true, energy_required = 3,
    ingredients = {
      {type = "item", name = "stone", amount = 1},
      {type = "fluid", name = "water", amount = 10}
    },
    results = {{type = "item", name = "cci-acid-additive", amount = 1}}
  },
  {
    type = "recipe", name = "cci-empty-can", subgroup = "cci-packaging", order = "a",
    categories = {"crafting"}, enabled = true, energy_required = 2,
    ingredients = {{type = "item", name = "iron-plate", amount = 2}},
    results = {{type = "item", name = "cci-empty-can", amount = 1}}
  },
  {
    type = "recipe", name = "cci-red-paint", subgroup = "cci-packaging", order = "b",
    categories = {"chemistry"}, enabled = true, energy_required = 3,
    ingredients = {
      {type = "item", name = "plastic-bar", amount = 1},
      {type = "item", name = "coal", amount = 1}
    },
    results = {{type = "item", name = "cci-red-paint", amount = 2}}
  },
  {
    type = "recipe", name = "cci-painted-can", subgroup = "cci-packaging", order = "c",
    categories = {"crafting"}, enabled = true, energy_required = 1,
    ingredients = {
      {type = "item", name = "cci-empty-can", amount = 1},
      {type = "item", name = "cci-red-paint", amount = 1}
    },
    results = {{type = "item", name = "cci-painted-can", amount = 1}}
  },
  {
    type = "recipe", name = "cci-label", subgroup = "cci-packaging", order = "d",
    categories = {"crafting"}, enabled = true, energy_required = 1,
    ingredients = {{type = "item", name = "plastic-bar", amount = 1}},
    results = {{type = "item", name = "cci-label", amount = 4}}
  },
  {
    type = "recipe", name = "cci-labeled-can", subgroup = "cci-packaging", order = "e",
    categories = {"crafting"}, enabled = true, energy_required = 1,
    ingredients = {
      {type = "item", name = "cci-painted-can", amount = 1},
      {type = "item", name = "cci-label", amount = 1}
    },
    results = {{type = "item", name = "cci-labeled-can", amount = 1}}
  },
  {
    type = "recipe", name = "cci-cola-syrup", subgroup = "cci-products", order = "a",
    categories = {"chemistry"}, enabled = true, energy_required = 5,
    ingredients = {
      {type = "item", name = "cci-sugar", amount = 4},
      {type = "item", name = "cci-caramel-colour", amount = 1},
      {type = "item", name = "cci-flavour-concentrate", amount = 1},
      {type = "item", name = "cci-caffeine", amount = 1},
      {type = "item", name = "cci-acid-additive", amount = 1},
      {type = "fluid", name = "water", amount = 20}
    },
    results = {{type = "fluid", name = "cci-cola-syrup", amount = 40}}
  },
  {
    type = "recipe", name = "cci-cola-can", subgroup = "cci-products", order = "b",
    categories = {"crafting-with-fluid"}, enabled = true, energy_required = 2,
    ingredients = {
      {type = "item", name = "cci-labeled-can", amount = 1},
      {type = "fluid", name = "cci-cola-syrup", amount = 10}
    },
    results = {{type = "item", name = "cci-cola-can", amount = 1}}
  },
  {
    type = "recipe", name = "cci-cola-crate", subgroup = "cci-products", order = "c",
    categories = {"crafting"}, enabled = true, energy_required = 3,
    ingredients = {
      {type = "item", name = "cci-cola-can", amount = 12},
      {type = "item", name = "wood", amount = 2}
    },
    results = {{type = "item", name = "cci-cola-crate", amount = 1}}
  }
}
data:extend(recipes)
