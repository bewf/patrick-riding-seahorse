local patrickmod = RegisterMod("Patrick Rides Seahorse", 1)

-- ============================================================
-- Patrick Riding Seahorse
--
-- by bëwf
-- ============================================================

local entityVariant = Isaac.GetEntityVariantByName("Patrick")

local config = {
    GiantMode = false,
    MusicEnabled = true,
}

local function loadConfig()
    if not patrickmod:HasData() then return end
    local ok, raw = pcall(function() return patrickmod:LoadData() end)
    if not ok or not raw or raw == "" then return end
    local giant, music = raw:match("^(%d),(%d)$")
    if giant then
        config.GiantMode = giant == "1"
        config.MusicEnabled = music == "1"
    end
end

local function saveConfig()
    local raw = (config.GiantMode and "1" or "0") .. "," .. (config.MusicEnabled and "1" or "0")
    pcall(function() patrickmod:SaveData(raw) end)
end

function patrickmod:onNewRoom()
    local room = Game():GetRoom()
    if room:GetType() == RoomType.ROOM_SHOP and room:IsFirstVisit() then
        Isaac.Spawn(EntityType.ENTITY_SHOPKEEPER, entityVariant, 0, Vector(125,380), Vector(0,0), nil)
    end
end

function patrickmod:onNpcUpdate(npc)
    if npc.Variant == entityVariant then
        local targetAnim = config.GiantMode and "Idle_Giant" or "Idle"
        local sprite = npc:GetSprite()
        if not sprite:IsPlaying(targetAnim) then
            sprite:Play(targetAnim, true)
        end
    end
end

patrickmod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, patrickmod.onNewRoom)
patrickmod:AddCallback(ModCallbacks.MC_NPC_UPDATE, patrickmod.onNpcUpdate, EntityType.ENTITY_SHOPKEEPER)

-- Replace the shop music with the seahorse song
local shopMusicId = Isaac.GetMusicIdByName("Patrick Seahorse Song")

function patrickmod:onUpdate()
    local room = Game():GetRoom()
    if config.MusicEnabled and room:GetType() == RoomType.ROOM_SHOP then
        local mus = MusicManager()
        if mus:GetCurrentMusicID() ~= shopMusicId then
            mus:Play(shopMusicId, 1)
        end
        mus:UpdateVolume()
    end
end

patrickmod:AddCallback(ModCallbacks.MC_POST_UPDATE, patrickmod.onUpdate)

-- Load saved settings + Mod Config Menu integration
local MCM_REGISTERED = false
patrickmod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, function()
    loadConfig()

    if ModConfigMenu == nil then return end
    if MCM_REGISTERED then return end
    MCM_REGISTERED = true

    local ok, err = pcall(function()
        ModConfigMenu.AddText("Patrick Rides Seahorse", "Info", "Patrick Rides Seahorse")
        ModConfigMenu.AddSpace("Patrick Rides Seahorse", "Info")
        ModConfigMenu.AddText("Patrick Rides Seahorse", "Info", "Version 1.0")

        ModConfigMenu.AddSetting("Patrick Rides Seahorse", "General", {
            Type = ModConfigMenu.OptionType.BOOLEAN,
            CurrentSetting = function()
                return config.GiantMode
            end,
            Display = function()
                return "Size: " .. (config.GiantMode and "MASSIVE" or "Normal")
            end,
            OnChange = function(n)
                config.GiantMode = n
                saveConfig()
            end,
            Info = {"Toggle between a normal-sized Patrick and the ridiculously oversized version."}
        })

        ModConfigMenu.AddSetting("Patrick Rides Seahorse", "General", {
            Type = ModConfigMenu.OptionType.BOOLEAN,
            CurrentSetting = function()
                return config.MusicEnabled
            end,
            Display = function()
                return "Seahorse Song: " .. (config.MusicEnabled and "On" or "Off")
            end,
            OnChange = function(n)
                config.MusicEnabled = n
                saveConfig()
            end,
            Info = {"Toggle the custom shop music on or off."}
        })

        ModConfigMenu.AddSpace("Patrick Rides Seahorse", "Info")
        ModConfigMenu.AddText("Patrick Rides Seahorse", "Info", "by bëwf")
    end)

    if not ok then
        Isaac.DebugString("Patrick Rides Seahorse Config Error: " .. tostring(err))
    end
end)