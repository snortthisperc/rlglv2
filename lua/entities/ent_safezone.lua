AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "RLGL Safe Zone"
ENT.Category = "Aether Events"
ENT.Spawnable = true
ENT.AdminOnly = true

-- Global variable to track winners across all safe zones
RLGLWinners = RLGLWinners or {}

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate1x8.mdl")
    self:SetMaterial("models/debug/debugwhite")
    self:SetColor(Color(0, 255, 255))
    
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
        end
        self:SetTrigger(true)
    end
end

function ENT:StartTouch(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    if ent._LastStrip and ent._LastStrip > CurTime() then return end
    ent._LastStrip = CurTime() + 0.5

    local stripToken = "weapon_redlight_participant"

    if not RLGLIsActive then return end

    local wep = ent:GetActiveWeapon()
    if not IsValid(wep) then return end
    if wep:GetClass() ~= stripToken then return end

    -- Check if player already won
    for _, winner in ipairs(RLGLWinners) do
        if winner == ent then return end -- Player already won, ignore
    end

    -- Add player to winners list
    table.insert(RLGLWinners, ent)
    local place = #RLGLWinners

    -- Only process first 3 winners
    if place > 3 then return end

    -- Visual feedback - flash green
    self:SetColor(Color(0, 255, 0))
    timer.Simple(0.4, function()
        if IsValid(self) then
            self:SetColor(Color(0, 255, 255))
        end
    end)

    -- Strip weapon from this player only
    ent:StripWeapon(stripToken)

    -- Determine place text
    local placeText = ""
    if place == 1 then
        placeText = "1st place!"
    elseif place == 2 then
        placeText = "2nd place!"
    elseif place == 3 then
        placeText = "last place!"
    end

    -- Announce to all players
    for _, ply in ipairs(player.GetAll()) do
        ply:ChatPrint("[RLGL] " .. ent:Nick() .. " has reached the safe-zone in " .. placeText)
    end

    -- If this is the 3rd winner, end the event
    if place == 3 then
        timer.Simple(1, function() -- Small delay for dramatic effect
            -- Strip weapons from all remaining participants
            for _, ply in ipairs(player.GetAll()) do
                if ply:HasWeapon(stripToken) then
                    ply:StripWeapon(stripToken)
                end
            end

            -- Stop the event
            if StopGlobalRLGLTimer then
                StopGlobalRLGLTimer()
            else
                print("[RLGL] StopGlobalRLGLTimer function is missing!")
            end

            -- Reset winners list for next event
            RLGLWinners = {}
        end)
    end
end
