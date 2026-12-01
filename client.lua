local Core = exports['vanta-core']:GetCoreObject({ 'Functions', 'Config' })
local camZPlus1 = 1500
local camZPlus2 = 50
local pointCamCoords = 75
local pointCamCoords2 = 0
local cam1Time = 500
local cam2Time = 1000
local choosingSpawn = false
local Houses = {}
local apartmentLocations = {} -- sent by qb-apartments with setupSpawns; replaces the old @qb-apartments/config.lua include
local cam = nil
local cam2 = nil

-- Functions

local function SetDisplay(bool)
    local translations = {}
    for k in pairs(Lang.fallback and Lang.fallback.phrases or Lang.phrases) do
        if k:sub(1, 3) == 'ui.' then -- the old check was always true and sent every phrase to the UI
            translations[k:sub(4)] = Lang:t(k)
        end
    end
    choosingSpawn = bool
    SetNuiFocus(bool, bool)
    SendNUIMessage({
        action = 'showUi',
        status = bool,
        translations = translations
    })
end

-- Registers a client event under its Vanta name and, while Vanta Core's QBCore compatibility is on,
-- under the old qb-spawn name that qb-apartments still triggers.
local function registerEvent(name, handler)
    RegisterNetEvent(name, handler)
    if Core.Config.Compat and Core.Config.Compat.QBCore then
        RegisterNetEvent((name:gsub('^vanta%-spawn:', 'qb-spawn:')), handler)
    end
end

-- Events

registerEvent('vanta-spawn:client:openUI', function(value)
    SetEntityVisible(PlayerPedId(), false)
    DoScreenFadeOut(250)
    Wait(1000)
    DoScreenFadeIn(250)
    local position = Core.Functions.GetPlayerData().position
    cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', position.x, position.y, position.z + camZPlus1, -85.00, 0.00, 0.00, 100.00, false, 0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1, true, true)
    Wait(500)
    SetDisplay(value)
end)

RegisterNetEvent('qb-houses:client:setHouseConfig', function(houseConfig)
    Houses = houseConfig
end)

registerEvent('vanta-spawn:client:setupSpawns', function(_, new, apps)
    if new then
        apartmentLocations = apps or {}
        SendNUIMessage({
            action = 'setupAppartements',
            locations = apartmentLocations,
            isNew = new
        })
        return
    end

    local houses = Core.Functions.TriggerCallback('vanta-spawn:server:getOwnedHouses') or {}
    local myHouses = {}
    for i = 1, #houses do
        local house = Houses[houses[i].house]
        if house then -- the house list may not have arrived yet, or the house was removed
            myHouses[#myHouses + 1] = {
                house = houses[i].house,
                label = house.adress,
            }
        end
    end

    Wait(500)
    SendNUIMessage({
        action = 'setupLocations',
        locations = Config.Spawns,
        houses = myHouses,
        isNew = new
    })
end)

-- NUI Callbacks

RegisterNUICallback('exit', function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'showUi',
        status = false
    })
    choosingSpawn = false
    cb('ok')
end)

local function SetCam(campos)
    cam2 = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', campos.x, campos.y, campos.z + camZPlus1, 300.00, 0.00, 0.00, 110.00, false, 0)
    PointCamAtCoord(cam2, campos.x, campos.y, campos.z + pointCamCoords)
    SetCamActiveWithInterp(cam2, cam, cam1Time, true, true)
    if DoesCamExist(cam) then
        DestroyCam(cam, true)
    end
    Wait(cam1Time)

    cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', campos.x, campos.y, campos.z + camZPlus2, 300.00, 0.00, 0.00, 110.00, false, 0)
    PointCamAtCoord(cam, campos.x, campos.y, campos.z + pointCamCoords2)
    SetCamActiveWithInterp(cam, cam2, cam2Time, true, true)
    SetEntityCoords(PlayerPedId(), campos.x, campos.y, campos.z)
end

-- Where the camera should look for a spawn option, or nil for an unknown one.
local function getSpawnCoords(spawnType, location)
    if spawnType == 'current' then
        return Core.Functions.GetPlayerData().position
    elseif spawnType == 'house' then
        local house = Houses[location]
        return house and house.coords and house.coords.enter
    elseif spawnType == 'normal' then
        local spawn = Config.Spawns[location]
        return spawn and spawn.coords
    elseif spawnType == 'appartment' then
        local apartment = apartmentLocations[location]
        return apartment and apartment.coords and apartment.coords.enter
    end
end

RegisterNUICallback('setCam', function(data, cb)
    local coords = getSpawnCoords(tostring(data.type), tostring(data.posname))
    DoScreenFadeOut(200)
    Wait(500)
    DoScreenFadeIn(200)
    if DoesCamExist(cam) then DestroyCam(cam, true) end
    if DoesCamExist(cam2) then DestroyCam(cam2, true) end
    if coords then SetCam(coords) end
    cb('ok')
end)

local function destroyCams()
    RenderScriptCams(false, true, 500, true, true)
    SetCamActive(cam, false)
    DestroyCam(cam, true)
    SetCamActive(cam2, false)
    DestroyCam(cam2, true)
end

RegisterNUICallback('chooseAppa', function(data, cb)
    local apartment = apartmentLocations[data.appType]
    if not apartment then return cb('ok') end
    local ped = PlayerPedId()
    SetDisplay(false)
    DoScreenFadeOut(500)
    Wait(5000)
    TriggerServerEvent('apartments:server:CreateApartment', data.appType, apartment.label, true)
    TriggerServerEvent('Vanta:Server:OnPlayerLoaded')
    FreezeEntityPosition(ped, false)
    destroyCams()
    SetEntityVisible(ped, true)
    cb('ok')
end)

local function PreSpawnPlayer()
    SetDisplay(false)
    DoScreenFadeOut(500)
    Wait(2000)
end

local function PostSpawnPlayer(ped)
    FreezeEntityPosition(ped, false)
    destroyCams()
    SetEntityVisible(PlayerPedId(), true)
    Wait(500)
    DoScreenFadeIn(250)
end

local function clearInsideMeta()
    TriggerServerEvent('qb-houses:server:SetInsideMeta', 0, false)
    TriggerServerEvent('qb-apartments:server:SetInsideMeta', 0, 0, false)
end

RegisterNUICallback('spawnplayer', function(data, cb)
    local location = tostring(data.spawnloc)
    local spawnType = tostring(data.typeLoc)
    local ped = PlayerPedId()
    local PlayerData = Core.Functions.GetPlayerData()

    if spawnType == 'current' then
        PreSpawnPlayer()
        local pos = PlayerData.position
        SetEntityCoords(ped, pos.x, pos.y, pos.z)
        SetEntityHeading(ped, pos.w or pos.a or 0.0) -- position used to have no heading (.a was always nil)
        FreezeEntityPosition(ped, false)

        local insideMeta = PlayerData.metadata['inside'] or {}
        local apartment = insideMeta.apartment or {}
        if insideMeta.house ~= nil then
            TriggerEvent('qb-houses:client:LastLocationHouse', insideMeta.house)
        elseif apartment.apartmentType ~= nil or apartment.apartmentId ~= nil then
            TriggerEvent('qb-apartments:client:LastLocationHouse', apartment.apartmentType, apartment.apartmentId)
        end
        TriggerServerEvent('Vanta:Server:OnPlayerLoaded')
        PostSpawnPlayer(ped)
    elseif spawnType == 'house' then
        PreSpawnPlayer()
        TriggerEvent('qb-houses:client:enterOwnedHouse', location)
        TriggerServerEvent('Vanta:Server:OnPlayerLoaded')
        clearInsideMeta()
        PostSpawnPlayer(ped)
    elseif spawnType == 'normal' then
        local spawn = Config.Spawns[location]
        if not spawn then return cb('ok') end -- unknown location from the UI
        local pos = spawn.coords
        PreSpawnPlayer()
        SetEntityCoords(ped, pos.x, pos.y, pos.z)
        TriggerServerEvent('Vanta:Server:OnPlayerLoaded')
        clearInsideMeta()
        Wait(500)
        SetEntityCoords(ped, pos.x, pos.y, pos.z)
        SetEntityHeading(ped, pos.w)
        PostSpawnPlayer(ped)
    end
    cb('ok')
end)

-- Threads

CreateThread(function()
    while true do
        Wait(0)
        if choosingSpawn then
            DisableAllControlActions(0)
        else
            Wait(1000)
        end
    end
end)

-- The page asks for the accent colour (Config.UI.Accent in vanta-core) once it has loaded
RegisterNUICallback('vantaAccent', function(_, cb)
    cb({ accent = exports['vanta-core']:GetUIAccent() })
end)
