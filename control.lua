
-- Coca-Cola Industries
-- Factorio 2.1.x
-- Creates large test deposits near the player and fills incomplete deposits.

local CHECK_INTERVAL = 120

-- Target number of resource tiles per deposit.
local TARGET_TILES = 100

-- Resource amount in each tile.
local AMOUNT_PER_TILE = 2500

-- Radius of each deposit in tiles.
local PATCH_RADIUS = 6

-- Search radius around the player for a suitable center.
local SEARCH_RADIUS = 40

local RESOURCE_CONFIG = {
  {
    name = "cci-sugarcane-patch",
    label = "sugarcane",
    offset_x = 12,
    offset_y = 0,
    angle = 0
  },
  {
    name = "cci-silica-sand-deposit",
    label = "silica sand",
    offset_x = -12,
    offset_y = 0,
    angle = math.pi
  }
}

local function log_cci(message)
  log("[Coca-Cola Industries] " .. message)
end

local function is_water(surface, position)
  local tile = surface.get_tile(position)

  if not tile then
    return true
  end

  -- Do not use collides_with("water-tile"):
  -- "water-tile" is not a valid collision layer in Factorio 2.1.
  return string.find(tile.name, "water", 1, true) ~= nil
end

local function count_resources(surface, resource_name, position)
  local found = surface.find_entities_filtered({
    name = resource_name,
    area = {
      {position.x - PATCH_RADIUS - 2, position.y - PATCH_RADIUS - 2},
      {position.x + PATCH_RADIUS + 2, position.y + PATCH_RADIUS + 2}
    }
  })

  return found and #found or 0
end

local function find_patch_center(player, config)
  local surface = player.surface

  local target = {
    x = player.position.x + config.offset_x,
    y = player.position.y + config.offset_y
  }

  -- Search near the preferred location first.
  local pos = surface.find_non_colliding_position(
    config.name,
    target,
    SEARCH_RADIUS,
    1
  )

  if pos and not is_water(surface, pos) then
    return pos
  end

  -- Fallback: search around the player in rings.
  for radius = 8, SEARCH_RADIUS, 4 do
    for step = 0, 31 do
      local angle = step * (2 * math.pi / 32) + config.angle

      local candidate = {
        x = player.position.x + math.cos(angle) * radius,
        y = player.position.y + math.sin(angle) * radius
      }

      pos = surface.find_non_colliding_position(
        config.name,
        candidate,
        5,
        1
      )

      if pos and not is_water(surface, pos) then
        return pos
      end
    end
  end

  return nil
end

local function find_existing_center(surface, resource_name, position)
  local found = surface.find_entities_filtered({
    name = resource_name,
    area = {
      {position.x - SEARCH_RADIUS, position.y - SEARCH_RADIUS},
      {position.x + SEARCH_RADIUS, position.y + SEARCH_RADIUS}
    }
  })

  if not found or #found == 0 then
    return nil
  end

  -- Pick the closest existing tile so we can fill out a small old deposit.
  local nearest = nil
  local nearest_distance = math.huge

  for _, entity in pairs(found) do
    if entity.valid then
      local dx = entity.position.x - position.x
      local dy = entity.position.y - position.y
      local distance = dx * dx + dy * dy

      if distance < nearest_distance then
        nearest = entity
        nearest_distance = distance
      end
    end
  end

  return nearest and nearest.position or nil
end

local function create_patch_tiles(surface, config, center)
  local created = 0

  -- A circular patch is less square-looking than a rectangular grid.
  for dx = -PATCH_RADIUS, PATCH_RADIUS do
    for dy = -PATCH_RADIUS, PATCH_RADIUS do
      local distance_squared = dx * dx + dy * dy

      if distance_squared <= PATCH_RADIUS * PATCH_RADIUS then
        local position = {
          x = math.floor(center.x) + dx + 0.5,
          y = math.floor(center.y) + dy + 0.5
        }

        if not is_water(surface, position) then
          -- Avoid creating duplicate resource tiles.
          local existing = surface.find_entities_filtered({
            name = config.name,
            position = position,
            radius = 0.2
          })

          if not existing or #existing == 0 then
            local can_place = surface.can_place_entity({
              name = config.name,
              position = position
            })

            if can_place then
              local entity = surface.create_entity({
                name = config.name,
                position = position,
                amount = AMOUNT_PER_TILE,
                raise_built = false
              })

              if entity and entity.valid then
                created = created + 1
              end
            end
          end
        end
      end
    end
  end

  return created
end

local function ensure_resource(player, config)
  if not player or not player.valid or not player.surface then
    return false
  end

  local surface = player.surface

  -- Find an old, possibly tiny deposit near the player.
  local center = find_existing_center(
    surface,
    config.name,
    player.position
  )

  if not center then
    center = find_patch_center(player, config)
  end

  if not center then
    log_cci(
      "Could not find land for " .. config.label ..
      " near player " .. player.index .. "; retrying."
    )
    return false
  end

  local before = count_resources(surface, config.name, center)

  if before >= TARGET_TILES then
    return true
  end

  local created = create_patch_tiles(surface, config, center)
  local after = count_resources(surface, config.name, center)

  log_cci(
    config.label ..
    ": tiles before=" .. before ..
    ", created=" .. created ..
    ", tiles after=" .. after
  )

  return after >= TARGET_TILES
end

local function ensure_test_deposits(player)
  if not player or not player.valid or not player.surface then
    return
  end

  local all_ok = true

  for _, config in pairs(RESOURCE_CONFIG) do
    local ok = ensure_resource(player, config)

    if not ok then
      all_ok = false
    end
  end

  storage.cci_spawn_deposits = storage.cci_spawn_deposits or {}

  if all_ok then
    storage.cci_spawn_deposits[player.index] = true
  else
    storage.cci_spawn_deposits[player.index] = nil
  end
end

script.on_init(function()
  storage.cci_spawn_deposits = {}
  for _, player in pairs(game.players) do
    ensure_test_deposits(player)
  end
end)

script.on_configuration_changed(function()
  storage.cci_spawn_deposits = {}
  for _, player in pairs(game.players) do
    ensure_test_deposits(player)
  end
end)

script.on_event(defines.events.on_player_created, function(event)
  ensure_test_deposits(game.get_player(event.player_index))
end)

script.on_event(defines.events.on_player_joined_game, function(event)
  ensure_test_deposits(game.get_player(event.player_index))
end)

script.on_event(defines.events.on_tick, function(event)
  if event.tick % CHECK_INTERVAL ~= 0 then
    return
  end

  for _, player in pairs(game.connected_players) do
    ensure_test_deposits(player)
  end
end)
