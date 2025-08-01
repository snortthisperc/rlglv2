AddCSLuaFile()
SWEP.PrintName = "RLGL Participant Token"
SWEP.Spawnable = true
SWEP.Category = "Aether Events"
SWEP.AdminOnly = false

SWEP.Instructions = "I love Events"
SWEP.Purpose = "Participate in RLGL Event"
SWEP.Author = "dr. snortthisperc"

SWEP.Base = "weapon_base"
SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.AutoSwitchTo = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary = SWEP.Primary

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:DrawHUD()
    local x, y = ScrW() / 2, ScrH() - 100
    local lineSpacing = 20
    
    draw.SimpleText("RLGL Participant", "DermaDefault", x, y - lineSpacing, Color(0, 255, 0), TEXT_ALIGN_CENTER)

    draw.SimpleText("Don't move on red light!", "DermaDefault", x, y, Color(255, 0, 0), TEXT_ALIGN_CENTER)

    draw.SimpleText("Reach the safezone to win!", "DermaDefault", x, y + lineSpacing, Color(255, 0, 0), TEXT_ALIGN_CENTER)

    draw.SimpleText("Attempting to equip other weapons is instant disqualification", "DermaDefault", x, y + (lineSpacing * 2), Color(255, 0, 0), TEXT_ALIGN_CENTER)
    
end

hook.Add("PlayerSwitchWeapon", "PlayerSwitchWeaponRLGLEvent", function(ply, oldWep, newWep)
    if IsValid(oldWep) and (oldWep:GetClass() == "weapon_redlight_participant") then
        return true
    end
end)

if SERVER then
    function SWEP:Think()
        local ply = self:GetOwner()
        if not IsValid(ply) or not ply:Alive() or not GetGlobalBool("RLGG_IsRedLight", false) then return end

        if ply:KeyDown(IN_FORWARD) or ply:KeyDown(IN_BACK) or
        ply:KeyDown(IN_MOVELEFT) or ply:KeyDown(IN_MOVERIGHT) or
        ply:KeyDown(IN_JUMP) then
            ply:EmitSound("npc/sniper/echo1.wav", 150, 100, 1)
            ply:GodDisable()
            ply:Kill()
        end
    end
end