local workshopUrl = CreateConVar("content_missing_notifier_workshop_link", "https://steamcommunity.com/sharedfiles/filedetails/?id=INSERT_WORKSHOP_ID", FCVAR_ARCHIVE, "The workshop URL that will be used.")
local contentReminderPopupDelay = CreateConVar("content_missing_notifier_popup_delay", "10", FCVAR_ARCHIVE, "The time in seconds before the message will actually pop up to the client if they're missing content.")
local contentReminderRepeatTime = CreateConVar("content_missing_notifier_repeat_time", "120", FCVAR_ARCHIVE, "The time in seconds before it'll remind the player in chat that they need to subscribe to the content. Set to 0 to disable.")
local contentReminderRepeatMessage = CreateConVar("content_missing_notifier_repeat_message", "You have not subscribed to the server content and will therefore see errors and missing textures.\nPlease type !content for the workshop URL to the content.", FCVAR_ARCHIVE, "The reminder message that will be sent. \\n is supported.")
local contentCommandEnabled = CreateConVar("content_missing_notifier_command_enabled", "1", FCVAR_ARCHIVE, "Whether or not the !content command is enabled.")

util.AddNetworkString("content_missing_notifier_request")

net.Receive("content_missing_notifier_request", function(len, ply)
    if not ply:IsValid() then return end
    net.Start("content_missing_notifier_request")
        net.WriteString(workshopUrl:GetString())
        net.WriteBool(false)
        net.WriteInt(contentReminderPopupDelay:GetInt(), 13)
        net.WriteInt(contentReminderRepeatTime:GetInt(), 13)
        net.WriteString(contentReminderRepeatMessage:GetString())
    net.Send(ply)
end)

hook.Add("PlayerSay", "PlayerSayContentMissingNotifier", function(ply, text)
    if contentCommandEnabled:GetBool() and string.lower(text) == "!content" then
        net.Start("content_missing_notifier_request")
            net.WriteString(workshopUrl:GetString())
            net.WriteBool(true)
        net.Send(ply)
        return ""
    end
end)