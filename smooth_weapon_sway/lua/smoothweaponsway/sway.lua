if SERVER then return end


local LastAng = Angle(0,0,0)
local Lag = Angle(0,0,0)


local JumpOffset = 0
local FallOffset = 0
local LandOffset = 0


local CrouchOffset = 0
local CrouchRoll = 0


local LastGround = true



hook.Add(
"CalcViewModelView",
"SmoothWeaponSway",
function(
weapon,
vm,
oldPos,
oldAng,
pos,
ang
)


    if not GetConVar("smooth_sway_enable"):GetBool() then
        return pos, ang
    end



    local strength =
        GetConVar("smooth_sway_strength"):GetFloat()


    local speed =
        GetConVar("smooth_sway_speed"):GetFloat()



    local newPos = pos
    local newAng = Angle(ang)



    --------------------------------
    -- CAMERA WEAPON SWAY
    --------------------------------


    local deltaP =
        math.AngleDifference(
            ang.p,
            LastAng.p
        )


    local deltaY =
        math.AngleDifference(
            ang.y,
            LastAng.y
        )


    LastAng = Angle(
        ang.p,
        ang.y,
        ang.r
    )



    Lag.p = Lerp(
        FrameTime()*speed,
        Lag.p,
        deltaP
    )


    Lag.y = Lerp(
        FrameTime()*speed,
        Lag.y,
        deltaY
    )



    newPos =
        newPos
        + ang:Right()
        * (-Lag.y * 0.03 * strength)


        + ang:Up()
        * (Lag.p * 0.03 * strength)



    newAng.p =
        newAng.p
        + Lag.p * 0.5 * strength


    newAng.y =
        newAng.y
        - Lag.y * 0.5 * strength


    newAng.r =
        newAng.r
        + Lag.y * 0.2 * strength




    --------------------------------
    -- JUMP / FALL / LAND
    --------------------------------


    local ply = LocalPlayer()


    if IsValid(ply) then



        if GetConVar("smooth_sway_jump_enable"):GetBool() then


            local ground =
                ply:IsOnGround()


            local vel =
                ply:GetVelocity().z



            -- начало прыжка

            if LastGround and not ground then

                JumpOffset = 0

            end




            -- вверх

            if not ground and vel > 0 then


                JumpOffset = Lerp(
                    FrameTime()*6,
                    JumpOffset,
                    GetConVar(
                    "smooth_sway_jump_strength"
                    ):GetFloat()
                )


                FallOffset = Lerp(
                    FrameTime()*6,
                    FallOffset,
                    0
                )




            -- вниз

            elseif not ground and vel < 0 then


                FallOffset = Lerp(
                    FrameTime()*5,
                    FallOffset,
                    -3
                )



            else


                JumpOffset = Lerp(
                    FrameTime()*10,
                    JumpOffset,
                    0
                )


                FallOffset = Lerp(
                    FrameTime()*10,
                    FallOffset,
                    0
                )


            end





            -- удар при приземлении

            if not LastGround and ground then


                LandOffset =
                    -GetConVar(
                    "smooth_sway_land_strength"
                    ):GetFloat()


            end



            LandOffset = Lerp(
                FrameTime()*12,
                LandOffset,
                0
            )



            LastGround = ground




            newPos =
                newPos
                + ang:Up()
                *
                (
                    JumpOffset
                    +
                    FallOffset
                    +
                    LandOffset
                )



            newAng.p =
                newAng.p
                +
                LandOffset * 0.4



        end




        --------------------------------
        -- CROUCH
        --------------------------------


        if GetConVar("smooth_sway_crouch_enable"):GetBool() then



            if ply:Crouching() then



                CrouchOffset = Lerp(
                    FrameTime()*8,
                    CrouchOffset,
                    -GetConVar(
                    "smooth_sway_crouch_strength"
                    ):GetFloat()
                )



                CrouchRoll = Lerp(
                    FrameTime()*8,
                    CrouchRoll,
                    -GetConVar(
                    "smooth_sway_crouch_roll"
                    ):GetFloat()
                )




            else



                CrouchOffset = Lerp(
                    FrameTime()*10,
                    CrouchOffset,
                    0
                )


                CrouchRoll = Lerp(
                    FrameTime()*10,
                    CrouchRoll,
                    0
                )



            end




            newPos =
                newPos
                + ang:Up()
                * CrouchOffset



            newAng.r =
                newAng.r
                + CrouchRoll



        end



    end



    return newPos, newAng


end)