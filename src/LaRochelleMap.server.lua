local workspace = game:GetService("Workspace")

local MAP_NAME = "LaRochelle"
local GROUND_Y = 0.6
local ROAD_WIDTH = 20
local SIDEWALK_WIDTH = 6

local wallColors = {
    Color3.fromRGB(232, 214, 180),
    Color3.fromRGB(224, 190, 150),
    Color3.fromRGB(210, 170, 130),
    Color3.fromRGB(238, 224, 196),
    Color3.fromRGB(196, 154, 120),
    Color3.fromRGB(226, 204, 170),
}

local function contains(values, target)
    for _, value in ipairs(values) do
        if value == target then
            return true
        end
    end
    return false
end

local function main()
    if workspace:FindFirstChild(MAP_NAME) then
        return
    end

    local map = Instance.new("Model")
    map.Name = MAP_NAME
    map.Parent = workspace

    local function box(name, size, position, material, color, options)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Position = position
        part.Anchored = true
        part.Material = material
        part.Color = color
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        for key, value in pairs(options or {}) do
            part[key] = value
        end
        part.Parent = map
        return part
    end

    local function cylinder(name, diameter, height, position, material, color, options)
        local part = box(name, Vector3.new(diameter, height, diameter), position, material, color, options)
        part.Shape = Enum.PartType.Cylinder
        return part
    end

    local function sphere(name, diameter, position, material, color, options)
        local part = box(name, Vector3.new(diameter, diameter, diameter), position, material, color, options)
        part.Shape = Enum.PartType.Ball
        return part
    end

    local function addLight(parent, color, brightness, range)
        local light = Instance.new("PointLight")
        light.Color = color
        light.Brightness = brightness
        light.Range = range
        light.Parent = parent
    end

    local function building(name, x, z, width, depth, floors, wallColor, facing)
        local floorHeight = 12
        local height = floors * floorHeight
        box(name, Vector3.new(width, height, depth), Vector3.new(x, GROUND_Y + height / 2, z), Enum.Material.Concrete, wallColor)
        box(name .. "Toit", Vector3.new(width + 4, 4, depth + 4), Vector3.new(x, GROUND_Y + height + 2, z), Enum.Material.Slate, Color3.fromRGB(156, 74, 54))

        local frontZ = z + facing * (depth / 2 + 0.3)
        local windowCount = math.max(2, math.floor(width / 22))
        local spacing = width / (windowCount + 1)
        for floor = 1, floors - 1 do
            for windowIndex = 1, windowCount do
                local windowX = x - width / 2 + spacing * windowIndex
                local windowY = GROUND_Y + floor * floorHeight + 5
                box(
                    name .. "Fenetre" .. floor .. "_" .. windowIndex,
                    Vector3.new(6, 6, 0.6),
                    Vector3.new(windowX, windowY, frontZ),
                    Enum.Material.Glass,
                    Color3.fromRGB(170, 210, 230),
                    { Transparency = 0.15 }
                )
            end
        end

        box(name .. "Porte", Vector3.new(6, 10, 0.8), Vector3.new(x, GROUND_Y + 5, frontZ), Enum.Material.Wood, Color3.fromRGB(80, 50, 35))
        if floors >= 4 then
            box(name .. "Cheminee", Vector3.new(6, 10, 6), Vector3.new(x + width * 0.25, GROUND_Y + height + 7, z), Enum.Material.Brick, Color3.fromRGB(120, 70, 55))
        end
    end

    local function tree(name, x, z)
        cylinder(name .. "Tronc", 4, 16, Vector3.new(x, GROUND_Y + 8, z), Enum.Material.Wood, Color3.fromRGB(90, 60, 40))
        sphere(name .. "Feuillage", 18, Vector3.new(x, GROUND_Y + 24, z), Enum.Material.Grass, Color3.fromRGB(70, 130, 70))
    end

    local function lamp(name, x, z, withLight)
        cylinder(name .. "Poteau", 2, 24, Vector3.new(x, GROUND_Y + 12, z), Enum.Material.Granite, Color3.fromRGB(50, 50, 55))
        local lampPart = box(name .. "Lampe", Vector3.new(4, 4, 4), Vector3.new(x, GROUND_Y + 26, z), Enum.Material.Glass, Color3.fromRGB(255, 220, 140), { Transparency = 0.2 })
        if withLight then
            addLight(lampPart, Color3.fromRGB(255, 220, 140), 1.5, 50)
        end
    end

    local function road(name, size, position, horizontal)
        box(name, size, position, Enum.Material.Pavement, Color3.fromRGB(70, 70, 75))
        if horizontal then
            box(name .. "TrottoirNord", Vector3.new(size.X, 0.6, SIDEWALK_WIDTH), Vector3.new(position.X, 0.3, position.Z - ROAD_WIDTH / 2 - SIDEWALK_WIDTH / 2), Enum.Material.Concrete, Color3.fromRGB(170, 170, 165))
            box(name .. "TrottoirSud", Vector3.new(size.X, 0.6, SIDEWALK_WIDTH), Vector3.new(position.X, 0.3, position.Z + ROAD_WIDTH / 2 + SIDEWALK_WIDTH / 2), Enum.Material.Concrete, Color3.fromRGB(170, 170, 165))
            local startX = position.X - size.X / 2 + 20
            local endX = position.X + size.X / 2 - 20
            for x = startX, endX, 40 do
                box(name .. "Marquage" .. x, Vector3.new(16, 0.1, 1), Vector3.new(x, 0.25, position.Z), Enum.Material.Concrete, Color3.fromRGB(230, 230, 220), { CanCollide = false })
            end
        else
            box(name .. "TrottoirOuest", Vector3.new(SIDEWALK_WIDTH, 0.6, size.Z), Vector3.new(position.X - ROAD_WIDTH / 2 - SIDEWALK_WIDTH / 2, 0.3, position.Z), Enum.Material.Concrete, Color3.fromRGB(170, 170, 165))
            box(name .. "TrottoirEst", Vector3.new(SIDEWALK_WIDTH, 0.6, size.Z), Vector3.new(position.X + ROAD_WIDTH / 2 + SIDEWALK_WIDTH / 2, 0.3, position.Z), Enum.Material.Concrete, Color3.fromRGB(170, 170, 165))
            local startZ = position.Z - size.Z / 2 + 20
            local endZ = position.Z + size.Z / 2 - 20
            for z = startZ, endZ, 40 do
                box(name .. "Marquage" .. z, Vector3.new(1, 0.1, 16), Vector3.new(position.X, 0.25, z), Enum.Material.Concrete, Color3.fromRGB(230, 230, 220), { CanCollide = false })
            end
        end
    end

    local function boat(name, x, z, vertical)
        local hullSize = vertical and Vector3.new(12, 6, 28) or Vector3.new(28, 6, 12)
        local cabinSize = vertical and Vector3.new(8, 8, 10) or Vector3.new(10, 8, 8)
        local sailSize = vertical and Vector3.new(0.5, 16, 10) or Vector3.new(10, 16, 0.5)
        box(name .. "Coque", hullSize, Vector3.new(x, 1, z), Enum.Material.Wood, Color3.fromRGB(110, 70, 40))
        box(name .. "Cabine", cabinSize, Vector3.new(x, 8, z), Enum.Material.Wood, Color3.fromRGB(220, 210, 190))
        cylinder(name .. "Mat", 2, 24, Vector3.new(x, 20, z), Enum.Material.Wood, Color3.fromRGB(90, 60, 40))
        box(name .. "Voile", sailSize, Vector3.new(x, 22, z), Enum.Material.Concrete, Color3.fromRGB(240, 240, 230), { Transparency = 0.1, CanCollide = false })
    end

    local function spawn(name, position)
        local part = Instance.new("SpawnLocation")
        part.Name = name
        part.Size = Vector3.new(12, 1, 12)
        part.Position = position
        part.Anchored = true
        part.Material = Enum.Material.Grass
        part.Color = Color3.fromRGB(80, 160, 90)
        part.Parent = map
    end

    box("Ocean", Vector3.new(1800, 4, 1800), Vector3.new(0, -6, 0), Enum.Material.Glass, Color3.fromRGB(40, 110, 160), { Transparency = 0.35 })
    box("IleLaRochelle", Vector3.new(760, 4, 460), Vector3.new(0, -2, -120), Enum.Material.Concrete, Color3.fromRGB(150, 150, 140))
    task.wait()

    local xRoads = { -280, -140, 0, 140, 280 }
    local zRoads = { -280, -140, 0, 80 }
    for index, x in ipairs(xRoads) do
        road("RueVerticale" .. index, Vector3.new(ROAD_WIDTH, 0.2, 400), Vector3.new(x, 0.1, -120), false)
    end
    for index, z in ipairs(zRoads) do
        road("RueHorizontale" .. index, Vector3.new(700, 0.2, ROAD_WIDTH), Vector3.new(0, 0.1, z), true)
    end
    task.wait()

    local xBounds = { -350, -280, -140, 0, 140, 280, 350 }
    local zBounds = { -350, -280, -140, 0, 80, 110 }
    for i = 1, #xBounds - 1 do
        for j = 1, #zBounds - 1 do
            local left = xBounds[i] + (contains(xRoads, xBounds[i]) and 22 or 20)
            local right = xBounds[i + 1] - (contains(xRoads, xBounds[i + 1]) and 22 or 20)
            local top = zBounds[j] + (contains(zRoads, zBounds[j]) and 22 or 20)
            local bottom = zBounds[j + 1] - (contains(zRoads, zBounds[j + 1]) and 22 or 20)
            local width = right - left
            local depth = bottom - top

            if width > 35 and depth > 35 then
                local centerX = (left + right) / 2
                local centerZ = (top + bottom) / 2
                if (i + j) % 8 == 0 then
                    box("Parc" .. i .. "_" .. j, Vector3.new(width, 0.4, depth), Vector3.new(centerX, 0.2, centerZ), Enum.Material.Grass, Color3.fromRGB(90, 140, 80))
                    tree("Arbre" .. i .. "_" .. j .. "A", left + 10, top + 10)
                    tree("Arbre" .. i .. "_" .. j .. "B", right - 10, bottom - 10)
                else
                    local gap = 8
                    local facing = (j % 2 == 0) and 1 or -1
                    if width >= depth then
                        local buildingWidth = (width - gap) / 2
                        local buildingDepth = depth - 8
                        building("Batiment" .. i .. "_" .. j .. "A", left + buildingWidth / 2, centerZ, buildingWidth, buildingDepth, 3 + ((i * 2 + j * 3) % 3), wallColors[(i * 3 + j * 5) % #wallColors + 1], facing)
                        building("Batiment" .. i .. "_" .. j .. "B", right - buildingWidth / 2, centerZ, buildingWidth, buildingDepth, 3 + ((i * 2 + j * 3 + 1) % 3), wallColors[(i * 3 + j * 5 + 2) % #wallColors + 1], -facing)
                    else
                        local buildingWidth = width - 8
                        local buildingDepth = (depth - gap) / 2
                        building("Batiment" .. i .. "_" .. j .. "A", centerX, top + buildingDepth / 2, buildingWidth, buildingDepth, 3 + ((i * 2 + j * 3) % 3), wallColors[(i * 3 + j * 5) % #wallColors + 1], facing)
                        building("Batiment" .. i .. "_" .. j .. "B", centerX, bottom - buildingDepth / 2, buildingWidth, buildingDepth, 3 + ((i * 2 + j * 3 + 1) % 3), wallColors[(i * 3 + j * 5 + 2) % #wallColors + 1], -facing)
                    end
                end
            end
        end
    end
    task.wait()

    box("BassinVieuxPort", Vector3.new(220, 2, 140), Vector3.new(0, -2, 180), Enum.Material.Glass, Color3.fromRGB(40, 110, 160), { Transparency = 0.35 })
    box("QuaiNord", Vector3.new(280, 3, 20), Vector3.new(0, 0, 100), Enum.Material.Granite, Color3.fromRGB(160, 155, 145))
    box("QuaiOuest", Vector3.new(20, 3, 180), Vector3.new(-120, 0, 180), Enum.Material.Granite, Color3.fromRGB(160, 155, 145))
    box("QuaiEst", Vector3.new(20, 3, 180), Vector3.new(120, 0, 180), Enum.Material.Granite, Color3.fromRGB(160, 155, 145))
    box("QuaiSudOuest", Vector3.new(80, 3, 20), Vector3.new(-80, 0, 260), Enum.Material.Granite, Color3.fromRGB(160, 155, 145))
    box("QuaiSudEst", Vector3.new(80, 3, 20), Vector3.new(80, 0, 260), Enum.Material.Granite, Color3.fromRGB(160, 155, 145))

    boat("BateauA", -50, 150, false)
    boat("BateauB", 45, 170, true)
    boat("BateauC", -35, 215, false)
    boat("BateauD", 55, 225, true)

    box("IlotTourDeLaLanterne", Vector3.new(60, 4, 60), Vector3.new(-80, 0, 290), Enum.Material.Granite, Color3.fromRGB(160, 155, 145))
    cylinder("TourDeLaLanterne", 36, 70, Vector3.new(-80, 37, 290), Enum.Material.Granite, Color3.fromRGB(170, 165, 155))
    local lantern = cylinder("LanterneDeLaTour", 28, 16, Vector3.new(-80, 80, 290), Enum.Material.Glass, Color3.fromRGB(255, 220, 120), { Transparency = 0.2 })
    cylinder("ToitDeLaTour", 32, 8, Vector3.new(-80, 92, 290), Enum.Material.Slate, Color3.fromRGB(60, 60, 65))
    addLight(lantern, Color3.fromRGB(255, 220, 120), 2, 120)

    lamp("LampeQuaiNordOuest", -100, 100, true)
    lamp("LampeQuaiNordEst", 100, 100, true)
    lamp("LampeQuaiOuest", -120, 180, false)
    lamp("LampeQuaiEst", 120, 180, false)

    spawn("SpawnCentre", Vector3.new(0, GROUND_Y + 0.5, -140))
    spawn("SpawnVieuxPort", Vector3.new(0, GROUND_Y + 0.5, 80))
    spawn("SpawnQuai", Vector3.new(-100, 2, 100))

    task.wait()
    print("Carte La Rochelle RP générée")
end

main()
