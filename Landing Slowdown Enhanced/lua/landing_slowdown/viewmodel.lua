if SERVER then return end

print("[Landing Slowdown] ViewModel loaded!")

local offset = 0
local target = 0


net.Receive("LandingSlowdown_Landed", function()

    local speed = net.ReadFloat()

    print("[Landing Slowdown] Weapon impact:", speed)

    target = math.Clamp(speed / 200, 0, 8)

end)


hook.Add(
    "CalcViewModelView",
    "LandingSlowdown_ViewModel",
    function(weapon, vm, oldPos, oldAng, pos, ang)

        offset = Lerp(
            FrameTime() * 15,
            offset,
            target
        )

        target = Lerp(
            FrameTime() * 5,
            target,
            0
        )


        local newPos = pos - ang:Up() * offset


        return newPos, ang

    end
)