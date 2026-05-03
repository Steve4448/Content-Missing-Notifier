local notifierEnabled = CreateConVar("content_missing_notifier_enabled", "1", FCVAR_ARCHIVE, "Set to 0 to disable the check/notification.")

hook.Add("InitPostEntity", "InitPostEntityContentMissingNotifier", function()
    if notifierEnabled:GetBool() and not file.Exists("lua/content_missing_notifier.lua", "GAME") then
        net.Start("content_missing_notifier_request")
        net.SendToServer()
    end
end)

local function printReminder(ply, msg)
    local msgs = string.Split(msg, "\\n")
    for _, m in ipairs(msgs) do
        ply:ChatPrint(m)
    end
    ply:ChatPrint("You can disable this reminder by typing \"content_missing_notifier_enabled 0\" in your console.")
end

net.Receive("content_missing_notifier_request", function(len)
    local workshopUrl = net.ReadString()
    local openLink = net.ReadBool()
    if openLink then
        gui.OpenURL(workshopUrl)
        return
    end
    local popupDelay = net.ReadInt(13)
    local repeatDelay = net.ReadInt(13)
    local repeatMessage = net.ReadString()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    timer.Simple(popupDelay, function()
        if not IsValid(ply) then return end
        local frame = vgui.Create("DFrame")
        frame:SetSize(375, 150)
        frame:Center()
        frame:SetTitle("Missing Server Content!")
        frame:MakePopup()

        local lbl = vgui.Create("DLabel", frame)
        lbl:SetColor(Color(148, 33, 33))
        lbl:SetText("You have not subscribed to the server content!")
        lbl:Dock(TOP)
        lbl:SetContentAlignment(5)
        lbl:DockMargin(10, 10, 10, 10)
        lbl:SetWrap(true)
        lbl:SetAutoStretchVertical(true)

        local lbl2 = vgui.Create("DLabel", frame)
        lbl2:SetText("Please visit the workshop and subscribe to all of the content.\nPlease note that you will need to relaunch your game afterwards.")
        lbl2:Dock(TOP)
        lbl2:SetContentAlignment(5)
        lbl2:DockMargin(10, 10, 10, 10)
        lbl2:SetWrap(true)
        lbl2:SetAutoStretchVertical(true)

        local btn = vgui.Create("DButton", frame)
        btn:SetText("Visit Workshop")
        btn:Dock(BOTTOM)
        btn:DockMargin(10, 0, 10, 10)
        btn.DoClick = function()
            gui.OpenURL(workshopUrl)
            frame:Close()
        end
        printReminder(ply, repeatMessage)
        if repeatDelay <= 0 then return end
        timer.Create("content_missing_reminder", repeatDelay, 0, function()
            if not notifierEnabled:GetBool() or not IsValid(ply) then
                timer.Remove("content_missing_reminder")
                return
            end
            printReminder(ply, repeatMessage)
        end)
    end)
end)