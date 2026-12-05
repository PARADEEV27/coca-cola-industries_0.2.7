
-- Coca-Cola Industries
-- Factorio 2.1.x

local MOD = "__coca-cola-industries__"

local function icon(name)
  return MOD .. "/graphics/icons/" .. name
end

local function make_item(name, icon_file, subgroup, order, stack_size)
  return {
    type = "item",
    name = name,
    icon = icon_file,
    icon_size = 64,
    subgroup = subgroup,
    order = order or ("z[cci]-" .. name),
    stack_size = stack_size or 100
  }
end

-- =========================================================
-- GROUPS
-- =========================================================

data:extend({
  {
    type = "item-group",
    name = "cci-production",
    order = "z[cci]",
    icon = icon("cola-crate.PNG"),
    icon_size = 64,
    inventory_order = "z"
  },
  {
    type = "item-subgroup",
    name = "cci-raw",
    group = "cci-production",
    order = "a"
  },
  {
    type = "item-subgroup",
    name = "cci-processing",
    group = "cci-production",
    order = "b"
  },
  {
    type = "item-subgroup",
    name = "cci-packaging",
    group = "cci-production",
    order = "c"
  },
  {
    type = "item-subgroup",
    name = "cci-products",
    group = "cci-production",
    order = "d"
  }
})

-- =========================================================
-- ITEMS
-- =========================================================

data:extend({
  make_item("cci-sugarcane", icon("sugarcane.PNG"), "cci-raw", "a"),
  make_item("cci-silica-sand", icon("silica-sand.PNG"), "cci-raw", "b"),

  make_item("cci-sugar", icon("sugar.PNG"), "cci-processing", "a"),
  make_item("cci-caramel-colour", icon("caramel-colour.PNG"), "cci-processing", "b"),
  make_item("cci-flavour-concentrate", "__base__/graphics/icons/chemical-plant.png", "cci-processing", "c"),
  make_item("cci-caffeine", "__base__/graphics/icons/solid-fuel.png", "cci-processing", "d"),
  make_item("cci-acid-additive", "__base__/graphics/icons/sulfur.png", "cci-processing", "e"),

  make_item("cci-empty-can", icon("cola-can.PNG"), "cci-packaging", "a"),
  make_item("cci-red-paint", icon("caramel-colour.PNG"), "cci-packaging", "b"),
  make_item("cci-painted-can", icon("cola-can.PNG"), "cci-packaging", "c"),
  make_item("cci-label", icon("cola-bottle.PNG"), "cci-packaging", "d"),
  make_item("cci-labeled-can", icon("cola-can.PNG"), "cci-packaging", "e"),

  make_item("cci-cola-can", icon("cola-can.PNG"), "cci-products", "a"),
  make_item("cci-cola-crate", icon("cola-crate.PNG"), "cci-products", "b")
})

-- =========================================================
-- COLA SYRUP
-- =========================================================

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

-- =========================================================
-- RESOURCE PROTOTYPES
-- =========================================================

local function clone_resource(source_name, new_name, result_name, map_color, texture)
  local source = data.raw.resource[source_name]

  if not source then
    error("[Coca-Cola Industries] Missing base resource: " .. source_name)
  end

  data:extend({
    {
      type = "autoplace-control",
      name = new_name,
      richness = true,
      order = "z[cci]-" .. new_name,
      category = "resource"
    }
  })

  local resource = table.deepcopy(source)
  resource.name = new_name
  resource.order = "z[cci]-" .. new_name
  resource.map_color = map_color

  resource.minable = {
    mining_time = 0.5,
    results = {
      {
        type = "item",
        name = result_name,
        amount = 1
      }
    }
  }

  -- Use an existing icon as the world resource sprite.
  -- This avoids references to missing graphics/entity PNG files.
  resource.stages = {
    sheet = {
      filename = texture,
      priority = "extra-high",
      size = 64,
      frame_count = 1,
      variation_count = 1
    }
  }

  resource.stage_counts = {1}

  resource.autoplace = table.deepcopy(source.autoplace or {})
  resource.autoplace.control = new_name
  resource.autoplace.default_enabled = true
  resource.autoplace.order = "z[cci]-" .. new_name

  data:extend({resource})
end

clone_resource(
  "iron-ore",
  "cci-sugarcane-patch",
  "cci-sugarcane",
  {r = 0.25, g = 0.65, b = 0.18},
  icon("sugarcane.PNG")
)

clone_resource(
  "stone",
  "cci-silica-sand-deposit",
  "cci-silica-sand",
  {r = 0.83, g = 0.77, b = 0.58},
  icon("silica-sand.PNG")
)

-- =========================================================
-- RECIPES
-- =========================================================

data:extend({
  {
    type = "recipe",
    name = "cci-sugar",
    subgroup = "cci-processing",
    order = "a",
    categories = {"crafting"},
    enabled = true,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "cci-sugarcane", amount = 3}
    },
    results = {
      {type = "item", name = "cci-sugar", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-caramel-colour",
    subgroup = "cci-processing",
    order = "b",
    categories = {"smelting"},
    enabled = true,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "cci-sugar", amount = 2}
    },
    results = {
      {type = "item", name = "cci-caramel-colour", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-flavour-concentrate",
    subgroup = "cci-processing",
    order = "c",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 4,
    ingredients = {
      {type = "item", name = "plastic-bar", amount = 1},
      {type = "item", name = "coal", amount = 1}
    },
    results = {
      {type = "item", name = "cci-flavour-concentrate", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-caffeine",
    subgroup = "cci-processing",
    order = "d",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "coal", amount = 1}
    },
    results = {
      {type = "item", name = "cci-caffeine", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-acid-additive",
    subgroup = "cci-processing",
    order = "e",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "stone", amount = 1},
      {type = "fluid", name = "water", amount = 10}
    },
    results = {
      {type = "item", name = "cci-acid-additive", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-empty-can",
    subgroup = "cci-packaging",
    order = "a",
    categories = {"crafting"},
    enabled = true,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "iron-plate", amount = 2}
    },
    results = {
      {type = "item", name = "cci-empty-can", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-red-paint",
    subgroup = "cci-packaging",
    order = "b",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "plastic-bar", amount = 1},
      {type = "item", name = "coal", amount = 1}
    },
    results = {
      {type = "item", name = "cci-red-paint", amount = 2}
    }
  },
  {
    type = "recipe",
    name = "cci-painted-can",
    subgroup = "cci-packaging",
    order = "c",
    categories = {"crafting"},
    enabled = true,
    energy_required = 1,
    ingredients = {
      {type = "item", name = "cci-empty-can", amount = 1},
      {type = "item", name = "cci-red-paint", amount = 1}
    },
    results = {
      {type = "item", name = "cci-painted-can", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-label",
    subgroup = "cci-packaging",
    order = "d",
    categories = {"crafting"},
    enabled = true,
    energy_required = 1,
    ingredients = {
      {type = "item", name = "plastic-bar", amount = 1}
    },
    results = {
      {type = "item", name = "cci-label", amount = 4}
    }
  },
  {
    type = "recipe",
    name = "cci-labeled-can",
    subgroup = "cci-packaging",
    order = "e",
    categories = {"crafting"},
    enabled = true,
    energy_required = 1,
    ingredients = {
      {type = "item", name = "cci-painted-can", amount = 1},
      {type = "item", name = "cci-label", amount = 1}
    },
    results = {
      {type = "item", name = "cci-labeled-can", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-cola-syrup",
    subgroup = "cci-products",
    order = "a",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "cci-sugar", amount = 4},
      {type = "item", name = "cci-caramel-colour", amount = 1},
      {type = "item", name = "cci-flavour-concentrate", amount = 1},
      {type = "item", name = "cci-caffeine", amount = 1},
      {type = "item", name = "cci-acid-additive", amount = 1},
      {type = "fluid", name = "water", amount = 20}
    },
    results = {
      {type = "fluid", name = "cci-cola-syrup", amount = 40}
    }
  },
  {
    type = "recipe",
    name = "cci-cola-can",
    subgroup = "cci-products",
    order = "b",
    categories = {"crafting-with-fluid"},
    enabled = true,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "cci-labeled-can", amount = 1},
      {type = "fluid", name = "cci-cola-syrup", amount = 10}
    },
    results = {
      {type = "item", name = "cci-cola-can", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cci-cola-crate",
    subgroup = "cci-products",
    order = "c",
    categories = {"crafting"},
    enabled = true,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "cci-cola-can", amount = 12},
      {type = "item", name = "wood", amount = 2}
    },
    results = {
      {type = "item", name = "cci-cola-crate", amount = 1}
    }
  }
})
