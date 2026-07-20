if SERVER then return end

LandingSlowdown = LandingSlowdown or {}

LandingSlowdown.Camera = {
    Pitch = 0,
    Roll = 0,
    TargetPitch = 0,
    TargetRoll = 0
}

net.Receive("LandingSlowdown_Landed", function()

    local speed = net.ReadFloat()

    local power = math.Clamp(speed / 250, 1, 6)

    LandingSlowdown.Camera.TargetPitch = power
    LandingSlowdown.Camera.TargetRoll = math.Rand(-power * 0.3, power * 0.3)

end)

hook.Add("CalcView", "LandingSlowdown_CameraShake", function(ply, pos, ang, fov)

    local cam = LandingSlowdown.Camera

    cam.Pitch = Lerp(FrameTime() * 12, cam.Pitch, cam.TargetPitch)
    cam.Roll = Lerp(FrameTime() * 12, cam.Roll, cam.TargetRoll)

    cam.TargetPitch = Lerp(FrameTime() * 2.5, cam.TargetPitch, 0)
    cam.TargetRoll = Lerp(FrameTime() * 2.5, cam.TargetRoll, 0)

    ang.p = ang.p + cam.Pitch
    ang.r = ang.r + cam.Roll

    return {
        origin = pos,
        angles = ang,
        fov = fov
    }

end)