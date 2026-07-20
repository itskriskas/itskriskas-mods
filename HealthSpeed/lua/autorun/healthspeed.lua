hook.Add("Think", "HealthSpeed", function()
    for _, ply in ipairs(player.GetAll()) do
        if not ply:Alive() then continue end

        local hp = ply:Health()

        if hp <= 20 then
            ply:SetWalkSpeed(80)
            ply:SetRunSpeed(120)
        elseif hp <= 50 then
            ply:SetWalkSpeed(120)
            ply:SetRunSpeed(180)
        else
            ply:SetWalkSpeed(200)
            ply:SetRunSpeed(400)
        end
    end
end)