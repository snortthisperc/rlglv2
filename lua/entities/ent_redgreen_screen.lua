AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "RLGL Doll"
ENT.Category = "Aether Events"
ENT.Spawnable = true
ENT.AdminOnly = true

RLGLIsActive = false

local RED_MAT = "models/debug/debugwhite"
local GREEN_MAT = "models/debug/debugwhite"

function ENT:Initialize()
    self:SetModel("models/doll/doll_props.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)

    self:SetColor(Color(0, 255, 0))
    self:SetMaterial(GREEN_MAT)
    self.IsRedLight = false
end

if SERVER then
    local allowedRanks = {
    ["senior_moderator"] = true,
    ["admin"] = true,
    ["veteranadmin"] = true,
    ["senioradmin"] = true,
    ["eventhost"] = true,
    ["head_mentor"] = true,
    ["event_manager"] = true,
    ["superadmin"] = true
}

    function ENT:SetLightState(isRed)
        self.IsRedLight = isRed
        if isRed then
            self:SetColor(Color(255, 0, 0))
            self:SetMaterial(RED_MAT)
            self:EmitSound("red-light.wav", 140)
        else
            self:SetColor(Color(0, 255, 0))
            self:SetMaterial(GREEN_MAT)
            self:EmitSound("green-light.wav", 140)
        end
    end

    function ENT:OnRemove()
    end

    local function BroadcastLightState(isRed)
        for _, ent in ipairs(ents.FindByClass("ent_redgreen_screen")) do
            if IsValid(ent) then
                ent:SetLightState(isRed)
            end
        end

        if isRed then
            timer.Simple(0.50, function()
                SetGlobalBool("RLGG_IsRedLight", true)
            end)
        else
            SetGlobalBool("RLGG_IsRedLight", false)
        end
    end

    function StartGlobalRLGLTimer()
        RLGLIsActive = true
        RLGLWinners = {}

        if timer.Exists("RLGG_GlobalLightTimer") then return end
        
        -- Start with red light and countdown
        BroadcastLightState(true) -- Start with red light
        
        -- Freeze all participants during countdown
        FreezeParticipants(true)
        
        -- Countdown timer
        local countdownTime = 10
        timer.Create("RLGG_CountdownTimer", 1, countdownTime, function()
            -- Display countdown to participants only
            for _, ply in ipairs(player.GetAll()) do
                if IsPlayerParticipant(ply) then
                    ply:PrintMessage(HUD_PRINTCENTER, "Red Light, Green Light Event starts in " .. countdownTime .. " seconds")
                end
            end
            
            countdownTime = countdownTime - 1
            
            -- When countdown ends, unfreeze players and start the normal timer
            if countdownTime <= 0 then
                -- Unfreeze participants
                FreezeParticipants(false)
                
                -- Clear countdown message
                for _, ply in ipairs(player.GetAll()) do
                    if IsPlayerParticipant(ply) then
                        ply:PrintMessage(HUD_PRINTCENTER, "")
                    end
                end
                
                BroadcastLightState(false) -- Switch to green light
                
                -- Create the normal alternating timer
                timer.Create("RLGG_GlobalLightTimer", 1, 0, function()
                    local curState = GetGlobalBool("RLGG_IsRedLight", false)
                    local nextState = not curState
                    
                    BroadcastLightState(nextState)
                    
                    local delay = math.random(2, 8)
                    timer.Adjust("RLGG_GlobalLightTimer", delay, 0)
                end)
            end
        end)
    end

    function IsPlayerParticipant(ply)
        if not IsValid(ply) then return false end
        local activeWeapon = ply:GetActiveWeapon()
        return IsValid(activeWeapon) and activeWeapon:GetClass() == "weapon_redlight_participant"
    end

    function StopGlobalRLGLTimer()
        RLGLIsActive = false
        timer.Remove("RLGG_GlobalLightTimer")
        timer.Remove("RLGG_CountdownTimer") -- Remove countdown timer
        
        -- Unfreeze all participants when stopping
        FreezeParticipants(false)
        
        -- Clear any remaining countdown messages
        for _, ply in ipairs(player.GetAll()) do
            if IsPlayerParticipant(ply) then
                ply:PrintMessage(HUD_PRINTCENTER, "")
            end
        end
        
        BroadcastLightState(false)
    end

    function FreezeParticipants(freeze)
        for _, ply in ipairs(player.GetAll()) do
            if IsPlayerParticipant(ply) then
                if freeze then
                    -- Store original move type before freezing
                    ply.OriginalMoveType = ply:GetMoveType()
                    ply:SetMoveType(MOVETYPE_NONE)
                    ply:Lock() -- Prevents interaction with entities
                else
                    -- Restore original move type
                    if ply.OriginalMoveType then
                        ply:SetMoveType(ply.OriginalMoveType)
                        ply.OriginalMoveType = nil
                    else
                        ply:SetMoveType(MOVETYPE_WALK) -- Default fallback
                    end
                    ply:UnLock() -- Re-enable interaction
                end
            end
        end
    end
    
hook.Add("PlayerSay", "RLGG_StartCommand", function(ply, text)
    text = string.lower(text)

    if text == "!startrlglevent" then
        local group = ply:GetUserGroup()
        print(ply:Nick() .. " tried to use RLGL command. Group: " .. group)

        if not allowedRanks[group] then
            print("Access denied for group: " .. group)
            return ""
        end

        StartGlobalRLGLTimer()
        ply:ChatPrint("[RLGL] Red Light Green Light event has started.")
        return ""
    end

    if text == "!stoprlglevent" then
        local group = ply:GetUserGroup()
        if not allowedRanks[group] then
            return ""
        end

        StopGlobalRLGLTimer()
        ply:ChatPrint("[RLGL] Red Light Green Light event has ended.")
        return ""
    end
end)
end