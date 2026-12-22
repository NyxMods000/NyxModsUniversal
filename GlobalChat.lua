local NyxModsUniversal = getgenv().NyxModsUniversal
local Window = NyxModsUniversal.Window

local DatabaseUrl = "https://database-16f3c-default-rtdb.firebaseio.com/"
local FireBaseUrl = DatabaseUrl .. "GlobalChat"

-- RELLENA ESTOS DOS DATOS
local API_KEY = "AIzaSyA6x3qnc9BlkpaVCvZiMC7Hahpa-Cal7qs" -- Firebase > Configuración del proyecto > General
-- UID de tu cuenta de admin (el mismo de las reglas). Es público y no sirve sin tu contraseña
local ADMIN_UID = "9UuTPrEnNWQTOwfFNa9m8YBpX332"
-- El botón de admin solo sale en el dispositivo que tenga este archivo (así tu UserId no va en el script)
local ADMIN_FILE = "NyxModsAdmin.txt"
local IsAdminDevice = isfile ~= nil and isfile(ADMIN_FILE)

local SESSION_FILE = "NyxModsGlobalChatSession.json"
local Request = request or (syn and syn.request) or http_request or (http and http.request) or (fluxus and fluxus.request)

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Client = Players.LocalPlayer

local MAX_MESSAGES = 50
local MAX_LENGTH = 100
local CONFIG_FILE = "NyxModsGlobalChat.json"

-- ===================== CONFIG =====================
local Defaults = {
	Mine = Color3.fromRGB(128, 0, 128),
	Other = Color3.fromRGB(255, 0, 0),
	Background = Color3.fromRGB(1, 1, 1),
	Text = Color3.fromRGB(233, 237, 239),
	Time = Color3.fromRGB(150, 165, 172),
	Name = Color3.fromRGB(83, 189, 235),
	Send = Color3.fromRGB(0, 168, 132),
}
-- "Defaults" son los colores base del ChatBox (sirven para identificar cada parte, no los cambies)
-- "Aurora" es el tema que se ve por defecto
local Aurora = {
	Mine = Color3.fromRGB(99, 86, 214),
	Other = Color3.fromRGB(36, 38, 56),
	Background = Color3.fromRGB(17, 18, 28),
	Text = Color3.fromRGB(240, 241, 250),
	Time = Color3.fromRGB(175, 177, 208),
	Name = Color3.fromRGB(129, 212, 250),
	Send = Color3.fromRGB(236, 100, 166),
}
local THEME_VERSION = 2

local Roles = { "Mine", "Other", "Background", "Text", "Time", "Name", "Send" }

local Settings = {
	Colors = table.clone(Aurora),
	ThemeVersion = THEME_VERSION,
	TextSize = 15,
	Rounding = 14,
	Interval = 2,
	ShowTime = true,
	ShowAvatar = true,
	Sound = true,
	ChatEnabled = true, -- apagado: no descarga ni muestra mensajes
	NotifyAll = false, -- notificación por cada mensaje
	NotifyReply = true, -- notificación cuando te responden
	TrustedStickers = true, -- stickers web solo desde los dominios de la lista
	Stickers = {},
	Alias = "", -- nombre falso del admin
	AliasAvatar = false, -- mostrar el avatar usando el nombre falso
}

-- ===================== DOMINIOS SEGUROS =====================
-- Coincidencia exacta: sitios donde quien sube la imagen no ve los registros
local SafeDomains = {
	-- GitHub
	["raw.githubusercontent.com"] = true,
	["user-images.githubusercontent.com"] = true,
	["avatars.githubusercontent.com"] = true,
	-- Alojamiento de imágenes
	["i.imgur.com"] = true,
	["i.ibb.co"] = true,
	["i.postimg.cc"] = true,
	["files.catbox.moe"] = true,
	-- Discord
	["cdn.discordapp.com"] = true,
	["media.discordapp.net"] = true,
	-- Stickers y GIF
	["media.tenor.com"] = true,
	["c.tenor.com"] = true,
	["i.giphy.com"] = true,
	["media.giphy.com"] = true,
	["media0.giphy.com"] = true,
	["media1.giphy.com"] = true,
	["media2.giphy.com"] = true,
	["media3.giphy.com"] = true,
	["media4.giphy.com"] = true,
	-- Redes sociales
	["i.redd.it"] = true,
	["preview.redd.it"] = true,
	["pbs.twimg.com"] = true,
	["i.pinimg.com"] = true,
	-- Bancos de imágenes y wikis
	["upload.wikimedia.org"] = true,
	["static.wikia.nocookie.net"] = true,
	["images.unsplash.com"] = true,
	["images.pexels.com"] = true,
	["cdn.pixabay.com"] = true,
	-- Roblox
	["tr.rbxcdn.com"] = true,
}

local function IsRobloxAsset(source)
	return string.match(source, "^rbxassetid://%d+$") ~= nil
		or string.match(source, "^rbxthumb://type=%a+&id=%d+&w=%d+&h=%d+$") ~= nil
end

local function IsSafeImage(source, allowWeb)
	if type(source) ~= "string" or #source > 500 then
		return false
	end
	if IsRobloxAsset(source) then
		return true
	end
	if not allowWeb or string.find(source, "[%s%c\\]") then
		return false
	end
	-- Solo https. Se rechazan "@", puertos y cualquier carácter raro en el dominio
	local host = string.match(source, "^https://([^/?#]+)")
	if not host or not string.match(host, "^[%w%.%-]+$") then
		return false
	end
	return SafeDomains[string.lower(host)] == true
end

-- Convierte un enlace de un pin (pin.it o pinterest.com/pin/...) en el enlace directo de la imagen
local function ResolvePinterest(url)
	local isPin = string.match(url, "^https://pin%.it/[%w]+/?$")
		or string.match(url, "^https://[%a]*%.?pinterest%.com/pin/[%w%-_]+")
	if not isPin then
		return url
	end

	local ok, Response = pcall(Request, { Url = url, Method = "GET" })
	if not ok or not Response or Response.StatusCode ~= 200 then
		return nil
	end

	local body = Response.Body
	local image = string.match(body, 'property="og:image"[^>]-content="(https://i%.pinimg%.com/[%w/_%.%-]+)"')
		or string.match(body, 'content="(https://i%.pinimg%.com/[%w/_%.%-]+)"[^>]-property="og:image"')
		or string.match(body, "https://i%.pinimg%.com/originals/[%w/_%-]+%.%a+")
		or string.match(body, "https://i%.pinimg%.com/736x/[%w/_%-]+%.%a+")
	return image
end

local function SaveConfig()
	if not writefile then
		return
	end
	local data = table.clone(Settings)
	data.Colors = {}
	for role, color in next, Settings.Colors do
		data.Colors[role] = color:ToHex()
	end
	pcall(function()
		writefile(CONFIG_FILE, HttpService:JSONEncode(data))
	end)
end

pcall(function()
	if isfile and isfile(CONFIG_FILE) then
		local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
		for key, value in next, data do
			if key == "Colors" then
				if data.ThemeVersion ~= THEME_VERSION then
					continue -- los colores guardados del tema anterior no se cargan
				end
				for role, hex in next, value do
					Settings.Colors[role] = Color3.fromHex(hex)
				end
			elseif key ~= "ThemeVersion" then
				Settings[key] = value
			end
		end
	end
end)

-- ===================== AUTENTICACIÓN =====================
local Session -- cuenta anónima de este jugador
local Admin -- sesión de administrador, solo en memoria
local Banned = false

local function Http(method, url, body, contentType)
	local ok, Response = pcall(Request, {
		Url = url,
		Method = method,
		Headers = { ["Content-Type"] = contentType or "application/json" },
		Body = body,
	})
	if not ok or not Response then
		return nil
	end
	local decoded
	pcall(function()
		decoded = HttpService:JSONDecode(Response.Body)
	end)
	if decoded == nil and type(Response.Body) == "string" then
		decoded = string.match(Response.Body, '^"(.*)"$') -- respuesta que es solo un texto
	end
	return Response.StatusCode, decoded
end

local function NewSession(data, id, refresh, uid)
	return {
		Token = data[id],
		Refresh = data[refresh],
		Uid = data[uid],
		Expires = os.time() + (tonumber(data.expiresIn or data.expires_in) or 3600) - 120,
	}
end

local function RefreshSession(refreshToken)
	local status, data = Http(
		"POST",
		"https://securetoken.googleapis.com/v1/token?key=" .. API_KEY,
		"grant_type=refresh_token&refresh_token=" .. HttpService:UrlEncode(refreshToken),
		"application/x-www-form-urlencoded"
	)
	if status == 200 and data then
		return NewSession(data, "id_token", "refresh_token", "user_id")
	end
	return nil, status
end

local function SaveSession()
	if writefile and Session then
		pcall(writefile, SESSION_FILE, HttpService:JSONEncode({ Refresh = Session.Refresh }))
	end
end

local function GetToken()
	if Session and os.time() < Session.Expires then
		return Session.Token
	end

	local saved = Session and Session.Refresh
	if not saved and isfile and isfile(SESSION_FILE) then
		pcall(function()
			saved = HttpService:JSONDecode(readfile(SESSION_FILE)).Refresh
		end)
	end

	if saved then
		local session, status = RefreshSession(saved)
		if session then
			Session = session
			SaveSession()
			return Session.Token
		end
		if status ~= 400 then
			return nil -- fallo de red: no se crea otra cuenta
		end
	end

	local status, data = Http(
		"POST",
		"https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=" .. API_KEY,
		HttpService:JSONEncode({ returnSecureToken = true })
	)
	if status == 200 and data then
		Session = NewSession(data, "idToken", "refreshToken", "localId")
		SaveSession()
		return Session.Token
	end
	warn("[GlobalChat] No se pudo iniciar sesión: " .. tostring(status))
	return nil
end

local function GetAdminToken()
	if Admin and os.time() >= Admin.Expires then
		Admin = RefreshSession(Admin.Refresh)
	end
	return Admin and Admin.Token
end

local function DbUrl(path, token)
	return DatabaseUrl .. path .. ".json?auth=" .. token
end

-- Vincula tu UserId a tu cuenta: así nadie más puede escribir con él
local Claimed = false
local function Claim()
	if Claimed then
		return true
	end
	local token = GetToken()
	if not token then
		return false
	end
	local url = DbUrl("Owners/" .. Client.UserId, token)
	local status, owner = Http("GET", url)
	if status == 200 and type(owner) ~= "string" then
		status = Http("PUT", url, HttpService:JSONEncode(Session.Uid))
		owner = status == 200 and Session.Uid or nil
	end
	Claimed = owner == Session.Uid
	return Claimed
end

local NameCache = {}
local function RealName(userId, fallback)
	if not NameCache[userId] then
		local ok, name = pcall(Players.GetNameFromUserIdAsync, Players, userId)
		if ok then
			NameCache[userId] = name
		end
	end
	return NameCache[userId] or fallback
end

local function NowMs()
	return DateTime.now().UnixTimestampMillis
end

-- Enlace de la imagen del avatar: no contiene el UserId
local AvatarUrl
local function MyAvatarUrl()
	if AvatarUrl then
		return AvatarUrl
	end
	local status, data = Http(
		"GET",
		"https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. Client.UserId .. "&size=150x150&format=Png&isCircular=false"
	)
	local item = status == 200 and type(data) == "table" and data.data and data.data[1]
	if item and item.state == "Completed" and string.match(item.imageUrl or "", "^https://tr%.rbxcdn%.com/") then
		AvatarUrl = item.imageUrl
	end
	return AvatarUrl
end

local function IdOf(data)
	return tonumber(data.UserId) or tonumber(data.Avatar)
end

-- ===================== UI =====================
local Tab = Window:Tab({
	Title = "Global Chat",
	Icon = "message-circle-text",
})

local Cache, Seen, Muted = {}, {}, {}
local LastKey
local Busy = false

local function Locked(fn)
	while Busy do
		task.wait(0.05)
	end
	Busy = true
	local ok, err = pcall(fn)
	Busy = false
	if not ok then
		warn("[GlobalChat] " .. tostring(err))
	end
end

local ChatBox

local function Notify(title, content)
	ChatBox:Log(title .. ": " .. string.sub(content, 1, 60), "success")
end

local PostMessage
local SetChatEnabled
local CHAT_OFF_TEXT = "Chat is off 💤\nUse the switch at the top to turn it on."

ChatBox = Tab:ChatBox({
	Title = "Global Chat",
	Height = 370,
	MaxMessages = MAX_MESSAGES,
	MyName = Client.Name,
	MyAvatar = Client.UserId,
	MyColor = Defaults.Mine,
	OtherColor = Defaults.Other,
	Background = Defaults.Background,
	Placeholder = "Message",
	HeaderSwitch = {
		Value = Settings.ChatEnabled,
		Callback = function(value)
			SetChatEnabled(value)
		end,
	},
	OnAddSticker = function(Link)
		local source = ResolvePinterest(Link)
		if not source or source == "" then
			return false, "Could not get the image from that link"
		end
		if not IsSafeImage(source, Settings.TrustedStickers) then
			return false, "That site is not allowed. Try Pinterest or ImgBB"
		end
		if table.find(Settings.Stickers, source) then
			return false, "You already have that sticker"
		end
		table.insert(Settings.Stickers, source)
		ChatBox:AddSticker(source)
		SaveConfig()
		return true
	end,
	OnRemoveSticker = function(source)
		local index = table.find(Settings.Stickers, source)
		if index then
			table.remove(Settings.Stickers, index)
			SaveConfig()
		end
	end,
	ShowInput = true,
	AutoAdd = false, -- los mensajes llegan desde Firebase, así no se duplican
	Stickers = {},
	MenuTitle = "Message Options",
	Callback = function(Message)
		PostMessage(Message)
	end,
	OnSticker = function(Sticker, Text)
		PostMessage(Text, Sticker)
	end,
})

-- ===================== ESTILOS =====================
local function Style(obj)
	if obj:IsA("UICorner") then
		if obj.Parent and obj.Parent:IsA("TextButton") and obj.Parent.AutomaticSize == Enum.AutomaticSize.Y and (obj:GetAttribute("Bubble") or obj.CornerRadius.Offset == 10) then
			obj:SetAttribute("Bubble", true)
			obj.CornerRadius = UDim.new(0, Settings.Rounding)
		end
		return
	end
	if not obj:IsA("GuiObject") then
		return
	end

	local props = { "BackgroundColor3" }
	if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
		table.insert(props, "TextColor3")
	end
	if obj:IsA("TextBox") then
		table.insert(props, "PlaceholderColor3")
	end

	for _, prop in next, props do
		local role = obj:GetAttribute("Role_" .. prop)
		if not role then
			for _, name in next, Roles do
				if obj[prop] == Defaults[name] then
					role = name
					obj:SetAttribute("Role_" .. prop, name)
					break
				end
			end
		end
		if role then
			obj[prop] = Settings.Colors[role]
		end
	end

	if obj:IsA("TextLabel") or obj:IsA("TextBox") then
		if obj:GetAttribute("Body") or (obj.TextSize == 15 and obj:GetAttribute("Role_TextColor3") == "Text") then
			obj:SetAttribute("Body", true)
			obj.TextSize = Settings.TextSize
		end
	end
end

local Root = ChatBox.ElementFrame

Root.DescendantAdded:Connect(function(obj)
	task.defer(Style, obj)
end)

local function ApplyStyles()
	task.spawn(function()
		Style(Root)
		for i, obj in next, Root:GetDescendants() do
			Style(obj)
			if i % 25 == 0 then
				task.wait(0.01)
			end
		end
	end)
end

-- ===================== MENSAJES =====================
local ReplyKey -- mensaje al que estás respondiendo

local function FindEntry(key)
	for _, entry in next, Cache do
		if entry.Key == key then
			return entry
		end
	end
	return nil
end

local function DisplayName(data)
	if data.Uid == ADMIN_UID then
		return tostring(data.Sender)
	end
	local id = IdOf(data)
	return id and id > 0 and RealName(id, "Desconocido") or "Desconocido"
end

local function Preview(data)
	local text = type(data.Message) == "string" and data.Message or ""
	if text == "" then
		return data.Sticker and "[sticker]" or ""
	end
	text = string.gsub(text, "%s+", " ")
	return string.sub(text, 1, 80)
end

local function IsMine(data)
	return IdOf(data) == Client.UserId or (data.Uid == ADMIN_UID and IsAdminDevice)
end

local function Render(entry)
	local data = entry.Data
	if type(data.Sender) ~= "string" then
		return
	end

	-- Las reglas obligan a que Uid sea la cuenta que escribe: la etiqueta no se puede falsificar
	local isOwner = data.Uid == ADMIN_UID
	local userId = IdOf(data)
	if userId and userId <= 0 then
		userId = nil
	end
	if not userId and not isOwner then
		return
	end

	local name = isOwner and data.Sender or RealName(userId, "Desconocido")
	if not isOwner and Muted[name] then
		return
	end

	local mine = userId == Client.UserId or (isOwner and IsAdminDevice)
	local text = type(data.Message) == "string" and string.sub(data.Message, 1, MAX_LENGTH) or ""
	local sticker = type(data.Sticker) == "string" and data.Sticker or nil

	-- Se verifica antes de cargar, también en tus propios mensajes
	if sticker and not IsSafeImage(sticker, Settings.TrustedStickers) then
		sticker = nil
		text = (text ~= "" and text .. "\n" or "") .. "[sticker blocked]"
	end

	local time = false
	if Settings.ShowTime and type(data.Time) == "number" then
		time = os.date("%H:%M", math.floor(data.Time / 1000))
	end

	local reply
	if type(data.ReplyTo) == "string" then
		local original = FindEntry(data.ReplyTo)
		if original then
			reply = { Sender = DisplayName(original.Data), Text = Preview(original.Data) }
		else
			reply = { Sender = "Reply", Text = "Message not available" }
		end
	end

	local msg = ChatBox:AddMessage({
		Reply = reply,
		Sender = string.sub(name, 1, 40),
		Text = text,
		Sticker = sticker,
		Tag = isOwner and { Text = "Owner", Color = Color3.fromRGB(255, 215, 0) } or nil,
		Avatar = Settings.ShowAvatar
				and (userId or (isOwner and IsSafeImage(data.Avatar, true) and data.Avatar))
			or nil,
		Side = mine and "Right" or "Left",
		Time = time,
	})
	msg.Key = entry.Key
	msg.UserId = userId
	msg.IsOwner = isOwner
	msg.Uid = type(data.Uid) == "string" and data.Uid or nil
end

local function Rerender()
	Locked(function()
		ChatBox:Clear()
		for _, entry in next, Cache do
			Render(entry)
			task.wait(0.01)
		end
		ChatBox:ScrollToBottom()
	end)
end

local Sound = Instance.new("Sound")
Sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
Sound.Volume = 0.5
Sound.Parent = game:GetService("SoundService")

-- ===================== FIREBASE =====================
local function LoadMessages()
	if Banned or not Settings.ChatEnabled then
		return
	end
	local token = GetToken()
	if not token then
		return
	end
	Locked(function()
		if not Settings.ChatEnabled then
			return
		end
		local url = DbUrl("GlobalChat", token) .. "&orderBy=%22%24key%22&limitToLast=" .. MAX_MESSAGES
		if LastKey then
			url = url .. "&startAt=%22" .. LastKey .. "%22"
		end

		local Response = Request({ Url = url, Method = "GET" })
		if not Response or Response.StatusCode ~= 200 then
			warn("[GlobalChat] GET " .. tostring(Response and Response.StatusCode))
			return
		end

		local body = HttpService:JSONDecode(Response.Body)
		if type(body) ~= "table" then
			return
		end

		local keys = {}
		for key in next, body do
			if not Seen[key] then
				table.insert(keys, key)
			end
		end
		table.sort(keys) -- las claves de Firebase ya van en orden de envío

		local firstLoad = LastKey == nil
		local ping = false
		local notes = 0

		for _, key in next, keys do
			Seen[key] = true
			LastKey = key
			if type(body[key]) == "table" then
				local entry = { Key = key, Data = body[key] }
				table.insert(Cache, entry)
				if #Cache > MAX_MESSAGES then
					table.remove(Cache, 1)
				end
				local ok, err = pcall(Render, entry)
				if not ok then
					warn("[GlobalChat] " .. tostring(err))
				end
				local data = body[key]
				if not IsMine(data) then
					local name = DisplayName(data)
					if not Muted[name] then
						ping = true
						local original = type(data.ReplyTo) == "string" and FindEntry(data.ReplyTo)
						-- Máximo 3 avisos por actualización para no llenar la pantalla
						if not firstLoad and notes < 3 then
							if Settings.NotifyReply and original and IsMine(original.Data) then
								notes = notes + 1
								ChatBox:Notify(name .. " replied to you", Preview(data), 6)
							elseif Settings.NotifyAll then
								notes = notes + 1
								ChatBox:Notify(name, Preview(data))
							end
						end
					end
				end
			end
			task.wait(0.01)
		end

		if ping and not firstLoad and Settings.Sound then
			Sound:Play()
		end
		if firstLoad then
			ChatBox:ScrollToBottom()
		end
	end)
end

SetChatEnabled = function(value)
	if Settings.ChatEnabled == value then
		return
	end
	Settings.ChatEnabled = value
	SaveConfig()
	ChatBox:SetEmptyText(not value and CHAT_OFF_TEXT or nil)

	task.spawn(function()
		-- Vacía la pantalla; al encender se vuelven a cargar los últimos mensajes
		Locked(function()
			ReplyKey = nil
			ChatBox:SetReplyBar(nil)
			ChatBox:Clear()
			table.clear(Cache)
			table.clear(Seen)
			LastKey = nil
		end)
		if Settings.ChatEnabled then
			LoadMessages()
		else
			ChatBox:SetEmptyText(CHAT_OFF_TEXT)
		end
	end)
end

local LastSend = 0

PostMessage = function(Text, Sticker)
	if not Settings.ChatEnabled then
		ChatBox:Notify("Chat is off", "Turn it on with the switch at the top")
		return
	end
	Text = string.sub(Text or "", 1, MAX_LENGTH)
	if not string.match(Text, "%S") and not Sticker then
		return
	end
	if os.clock() - LastSend < 1 then
		ChatBox:Log("Wait a moment before sending again", "warn")
		return
	end
	if Sticker and not IsSafeImage(Sticker, Settings.TrustedStickers) then
		ChatBox:Log("Sticker blocked: untrusted link", "warn")
		return
	end
	LastSend = os.clock()

	local token, uid
	local sender, userId = Client.Name, tostring(Client.UserId)
	local adminToken = GetAdminToken()
	local avatar

	if adminToken then
		-- Con sesión de admin el mensaje lleva la etiqueta Owner
		token, uid = adminToken, Admin.Uid
		if Settings.Alias ~= "" then
			-- Con nombre falso no se guarda tu UserId en la base
			sender, userId = Settings.Alias, "0"
			if Settings.AliasAvatar then
				avatar = MyAvatarUrl()
				if not avatar then
					ChatBox:Log("No se pudo obtener tu avatar", "warn")
				end
			end
		end
	else
		if Banned then
			return
		end
		if not Claim() then
			ChatBox:Log("Your account could not be verified", "error")
			return
		end
		token = GetToken()
		if not token then
			ChatBox:Log("Not connected", "error")
			return
		end
		uid = Session.Uid
	end

	local replyTo = ReplyKey

	local status = Http(
		"POST",
		DbUrl("GlobalChat", token),
		HttpService:JSONEncode({
			Sender = sender,
			Message = Text,
			Uid = uid,
			UserId = userId,
			Sticker = Sticker,
			Avatar = avatar,
			ReplyTo = replyTo,
			Time = { [".sv"] = "timestamp" },
		})
	)

	if status == 200 then
		if ReplyKey == replyTo then
			ReplyKey = nil
			ChatBox:SetReplyBar(nil)
		end
		LoadMessages()
	else
		ChatBox:Log("Failed to send message (" .. tostring(status) .. ")", "error")
	end
end

-- ===================== MENÚ DE MENSAJE =====================
local function Copy(value)
	local fn = setclipboard or toclipboard
	if fn then
		fn(tostring(value))
		Notify("Copied", tostring(value))
	else
		ChatBox:Log("Clipboard not supported", "error")
	end
end

ChatBox:RemoveMessageAction("Copiar texto")
ChatBox:RemoveMessageAction("Copiar URL del sticker")

ChatBox:AddMessageAction({
	Title = "Reply",
	Section = "General",
	Visible = function(msg) return msg.Key ~= nil end,
	Callback = function(msg)
		local entry = FindEntry(msg.Key)
		if entry then
			ReplyKey = msg.Key
			ChatBox:SetReplyBar(msg.Sender, Preview(entry.Data), function()
				ReplyKey = nil
			end)
		end
	end,
})
ChatBox:AddMessageAction({
	Title = "Copy Message",
	Section = "General",
	Visible = function(msg) return msg.Text ~= "" end,
	Callback = function(msg) Copy(msg.Text) end,
})
ChatBox:AddMessageAction({
	Title = "Copy Sticker URL",
	Section = "General",
	Visible = function(msg) return msg.Sticker ~= nil end,
	Callback = function(msg) Copy(msg.Sticker) end,
})
ChatBox:AddMessageAction({
	Title = "Save Sticker",
	Section = "General",
	Visible = function(msg)
		return msg.Sticker ~= nil
			and IsSafeImage(msg.Sticker, Settings.TrustedStickers)
			and not table.find(Settings.Stickers, msg.Sticker)
	end,
	Callback = function(msg)
		table.insert(Settings.Stickers, msg.Sticker)
		ChatBox:AddSticker(msg.Sticker)
		SaveConfig()
		ChatBox:Log("Sticker saved", "success")
	end,
})
ChatBox:AddMessageAction({
	Title = "Remove Saved Sticker",
	Section = "General",
	Visible = function(msg)
		return msg.Sticker ~= nil and table.find(Settings.Stickers, msg.Sticker) ~= nil
	end,
	Callback = function(msg)
		local index = table.find(Settings.Stickers, msg.Sticker)
		if index then
			table.remove(Settings.Stickers, index)
			ChatBox:RemoveSticker(msg.Sticker)
			SaveConfig()
			ChatBox:Log("Sticker removed", "warn")
		end
	end,
})
ChatBox:AddMessageAction({
	Title = "Copy Username",
	Section = "General",
	Callback = function(msg) Copy(msg.Sender) end,
})
ChatBox:AddMessageAction({
	Title = "Copy User ID",
	Section = "General",
	Visible = function(msg) return msg.UserId ~= nil end,
	Callback = function(msg) Copy(msg.UserId) end,
})
ChatBox:AddMessageAction({
	Title = "Hide Message",
	Section = "General",
	Callback = function(msg)
		for i, entry in next, Cache do
			if entry.Key == msg.Key then
				table.remove(Cache, i)
				break
			end
		end
		msg:Remove()
	end,
})
ChatBox:AddMessageAction({
	Title = "Mute User",
	Section = "General",
	Visible = function(msg) return not msg.IsOwner and msg.Sender ~= Client.Name end,
	Callback = function(msg)
		Muted[msg.Sender] = true
		Rerender()
	end,
})

-- ===================== PANEL DE CONFIG =====================
local Panel = ChatBox.Settings
local Pickers = {}

local function Header(title)
	Panel:Section({ Title = title, TextSize = 17 })
end

local Names = {
	Mine = "My Bubble",
	Other = "Other Bubbles & Panels",
	Background = "Background",
	Text = "Text",
	Time = "Time",
	Name = "Username",
	Send = "Send Button",
}

Header("🎨 Colors")

for _, role in next, Roles do
	Pickers[role] = Panel:Colorpicker({
		Title = Names[role],
		Default = Settings.Colors[role],
		Callback = function(color)
			Settings.Colors[role] = color
			ApplyStyles()
			SaveConfig()
		end,
	})
	task.wait(0.01)
end

local function SetColors(colors)
	for _, role in next, Roles do
		Settings.Colors[role] = colors[role] or Aurora[role]
		Pickers[role]:Update(Settings.Colors[role])
		task.wait(0.01)
	end
	ApplyStyles()
	SaveConfig()
end

local Themes = {
	Aurora = {},
	WhatsApp = {
		Mine = Color3.fromRGB(0, 92, 75),
		Other = Color3.fromRGB(32, 44, 51),
		Background = Color3.fromRGB(11, 20, 26),
	},
	Ocean = {
		Mine = Color3.fromRGB(0, 105, 160),
		Other = Color3.fromRGB(20, 50, 80),
		Background = Color3.fromRGB(5, 15, 30),
	},
	Midnight = {
		Mine = Color3.fromRGB(70, 60, 150),
		Other = Color3.fromRGB(35, 35, 45),
		Background = Color3.fromRGB(12, 12, 18),
	},
}

Header("✨ Appearance")

Panel:Dropdown({
	Title = "Theme",
	Values = { "Aurora", "WhatsApp", "Ocean", "Midnight" },
	Callback = function(name)
		if Themes[name] then
			SetColors(Themes[name])
		end
	end,
})

Panel:Slider({
	Title = "Text Size",
	Value = { Min = 12, Max = 18, Default = Settings.TextSize },
	Callback = function(value)
		Settings.TextSize = tonumber(value)
		ApplyStyles()
		SaveConfig()
	end,
})

Panel:Slider({
	Title = "Bubble Rounding",
	Value = { Min = 0, Max = 20, Default = Settings.Rounding },
	Callback = function(value)
		Settings.Rounding = tonumber(value)
		ApplyStyles()
		SaveConfig()
	end,
})

Header("💬 Chat")

Panel:Slider({
	Title = "Refresh (seconds)",
	Value = { Min = 1, Max = 10, Default = Settings.Interval },
	Callback = function(value)
		Settings.Interval = tonumber(value)
		SaveConfig()
	end,
})

local function AddToggle(title, key, rerender)
	Panel:Toggle({
		Title = title,
		Value = Settings[key],
		Callback = function(value)
			if Settings[key] == value then
				return
			end
			Settings[key] = value
			SaveConfig()
			if rerender then
				task.spawn(Rerender)
			end
		end,
	})
end

AddToggle("Show Time", "ShowTime", true)
AddToggle("Show Avatars", "ShowAvatar", true)

Header("🔔 Notifications")
AddToggle("Message Sound", "Sound", false)
AddToggle("Notify Every Message", "NotifyAll", false)
AddToggle("Notify Replies", "NotifyReply", false)

Header("🖼️ Stickers")
AddToggle("Trusted Web Stickers", "TrustedStickers", true)

local NewSticker = ""

Panel:Input({
	Title = "New Sticker",
	Placeholder = "rbxassetid:// or URL",
	Callback = function(value)
		NewSticker = string.gsub(value, "%s", "")
	end,
})

Panel:Button({
	Title = "Add Sticker",
	Callback = function()
		local source = ResolvePinterest(NewSticker)
		if not source then
			ChatBox:Log("Could not get the image from that pin", "error")
			return
		end
		if not IsSafeImage(source, Settings.TrustedStickers) then
			ChatBox:Log("Sticker blocked: untrusted link", "warn")
			return
		end
		if not table.find(Settings.Stickers, source) then
			table.insert(Settings.Stickers, source)
			ChatBox:AddSticker(source)
			SaveConfig()
		end
	end,
})

Panel:Button({
	Title = "Remove All Stickers",
	Callback = function()
		for _, source in next, Settings.Stickers do
			ChatBox:RemoveSticker(source)
			task.wait(0.01)
		end
		Settings.Stickers = {}
		SaveConfig()
	end,
})

Header("🧹 Other")

Panel:Button({
	Title = "Unmute Everyone",
	Callback = function()
		table.clear(Muted)
		Rerender()
	end,
})

Panel:Button({
	Title = "Clear My Screen",
	Callback = function()
		Locked(function()
			table.clear(Cache)
			ChatBox:Clear()
		end)
	end,
})

Panel:Button({
	Title = "Reset Colors",
	Callback = function()
		SetColors(Aurora)
	end,
})

-- ===================== PANTALLA DE BANEO Y ADVERTENCIAS =====================
local BanScreen
local WarnScreen

-- Tiempo que falta hasta "untilMs" en texto
local function Remaining(untilMs)
	local seconds = math.max(0, math.ceil((untilMs - NowMs()) / 1000))
	local days = math.floor(seconds / 86400)
	local hours = math.floor(seconds % 86400 / 3600)
	local minutes = math.ceil(seconds % 3600 / 60)
	if days > 0 then
		return days .. "d " .. hours .. "h"
	elseif hours > 0 then
		return hours .. "h " .. minutes .. "m"
	end
	return minutes .. "m"
end

local function IsActive(ban)
	if ban == nil then
		return false
	end
	if type(ban) == "table" and type(ban.Until) == "number" then
		return ban.Until > NowMs()
	end
	return true
end

local function CloseWarning()
	if WarnScreen then
		WarnScreen:Destroy()
		WarnScreen = nil
	end
end

local function SetBanned(ban)
	if not ban then
		if Banned then
			Banned = false
			if BanScreen then
				BanScreen:Destroy()
				BanScreen = nil
			end
			table.clear(Seen)
			LastKey = nil
		end
		return
	end

	if not Banned then
		Banned = true
		CloseWarning()
		BanScreen = Instance.new("TextButton")
		BanScreen.Size = UDim2.fromScale(1, 1)
		BanScreen.BackgroundColor3 = Color3.fromRGB(60, 10, 15)
		BanScreen.AutoButtonColor = false
		BanScreen.TextColor3 = Color3.fromRGB(255, 200, 200)
		BanScreen.TextSize = 17
		BanScreen.TextWrapped = true
		BanScreen.Font = Enum.Font.GothamBold
		BanScreen.ZIndex = 100
		BanScreen.Parent = Root
		Locked(function()
			table.clear(Cache)
			ChatBox:Clear()
		end)
	end

	local data = type(ban) == "table" and ban or {}
	local text = "⛔ ESTÁS BANEADO\n\n"
	if type(data.Reason) == "string" and data.Reason ~= "" then
		text = text .. "Razón: " .. data.Reason .. "\n\n"
	end
	if type(data.Until) == "number" then
		text = text .. "Tiempo restante: " .. Remaining(data.Until)
	else
		text = text .. "Ban permanente"
	end
	BanScreen.Text = text
end

local function ShowWarning(data)
	if WarnScreen then
		return
	end

	local screen = Instance.new("TextButton")
	screen.Size = UDim2.fromScale(1, 1)
	screen.BackgroundColor3 = Color3.fromRGB(45, 34, 5)
	screen.AutoButtonColor = false
	screen.Text = ""
	screen.ZIndex = 90
	screen.Parent = Root
	WarnScreen = screen

	local function line(y, height, content, size, color)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.new(0, 14, 0, y)
		label.Size = UDim2.new(1, -28, 0, height)
		label.Text = content
		label.TextSize = size
		label.TextColor3 = color
		label.TextWrapped = true
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Font = Enum.Font.GothamBold
		label.Parent = screen
	end

	line(12, 28, "⚠️ ADVERTENCIA", 20, Color3.fromRGB(255, 205, 60))
	line(48, 40, tostring(data.Title or ""), 17, Color3.fromRGB(255, 255, 255))
	line(94, 130, tostring(data.Body or ""), 14, Color3.fromRGB(235, 225, 200))

	local accept = Instance.new("TextButton")
	accept.AnchorPoint = Vector2.new(0.5, 1)
	accept.Position = UDim2.new(0.5, 0, 1, -12)
	accept.Size = UDim2.new(0.7, 0, 0, 36)
	accept.BackgroundColor3 = Color3.fromRGB(190, 140, 20)
	accept.TextColor3 = Color3.fromRGB(255, 255, 255)
	accept.TextSize = 14
	accept.Font = Enum.Font.GothamBold
	accept.Parent = screen
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = accept

	-- El botón se activa a los 3 segundos para que dé tiempo a leer
	local ready = false
	task.spawn(function()
		for i = 3, 1, -1 do
			accept.Text = "Espera " .. i .. "..."
			task.wait(1)
		end
		accept.Text = "Entendido"
		ready = true
	end)

	accept.MouseButton1Click:Connect(function()
		if not ready then
			return
		end
		ready = false
		local token = GetToken()
		if token and Http("DELETE", DbUrl("Warnings/" .. Client.UserId, token)) == 200 then
			CloseWarning()
		else
			ready = true
			ChatBox:Log("Could not confirm, try again", "error")
		end
	end)
end

local function CheckBan()
	local token = GetToken()
	if not token then
		return
	end
	Claim() -- necesario para poder leer tus advertencias
	local status1, byUser = Http("GET", DbUrl("Bans/users/" .. Client.UserId, token))
	local status2, byUid = Http("GET", DbUrl("Bans/uids/" .. Session.Uid, token))
	if status1 ~= 200 or status2 ~= 200 then
		return
	end

	-- Firebase responde "null" si no existe
	local ban = (IsActive(byUser) and byUser) or (IsActive(byUid) and byUid) or nil
	SetBanned(ban)

	if not ban then
		local status, warning = Http("GET", DbUrl("Warnings/" .. Client.UserId, token))
		if status == 200 then
			if type(warning) == "table" then
				ShowWarning(warning)
			else
				CloseWarning()
			end
		end
	end
end

-- ===================== PANEL DE ADMINISTRACIÓN =====================
if IsAdminDevice then
	local white = Color3.fromRGB(245, 245, 250)
	local soft = Color3.fromRGB(160, 163, 190)
	local dark = Color3.fromRGB(20, 21, 30)
	local card = Color3.fromRGB(34, 36, 50)
	local field = Color3.fromRGB(46, 48, 66)
	local red = Color3.fromRGB(190, 55, 70)
	local green = Color3.fromRGB(40, 140, 90)
	local accent = Color3.fromRGB(108, 92, 231)

	local function make(class, props, parent)
		local obj = Instance.new(class)
		for key, value in next, props do
			obj[key] = value
		end
		obj.Parent = parent
		return obj
	end

	local function round(obj, radius)
		make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, obj)
		return obj
	end

	local function text(parent, content, size, color, props)
		local obj = make("TextLabel", {
			BackgroundTransparency = 1,
			Text = content,
			TextSize = size,
			TextColor3 = color or white,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, parent)
		for key, value in next, props or {} do
			obj[key] = value
		end
		return obj
	end

	local function button(parent, content, color, props)
		local obj = make("TextButton", {
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Text = content,
			TextSize = 13,
			TextColor3 = white,
			Font = Enum.Font.GothamBold,
		}, parent)
		for key, value in next, props or {} do
			obj[key] = value
		end
		return round(obj)
	end

	local function input(parent, placeholder, props)
		local obj = make("TextBox", {
			BackgroundColor3 = field,
			BorderSizePixel = 0,
			PlaceholderText = placeholder,
			PlaceholderColor3 = soft,
			Text = "",
			TextSize = 13,
			TextColor3 = white,
			Font = Enum.Font.GothamMedium,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
		}, parent)
		for key, value in next, props or {} do
			obj[key] = value
		end
		return round(obj)
	end

	local Open = make("TextButton", {
		Position = UDim2.new(1, -74, 0, 3),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 1,
		Text = "🛡️",
		TextSize = 18,
		TextColor3 = white,
	}, Root)

	local Panel = make("TextButton", {
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 1, -38),
		BackgroundColor3 = dark,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 30,
	}, Root)

	local TabBar = make("Frame", {
		Position = UDim2.fromOffset(8, 6),
		Size = UDim2.new(1, -16, 0, 30),
		BackgroundTransparency = 1,
	}, Panel)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, TabBar)

	local Body = make("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 1, -42),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, Panel)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Body)
	make("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
	}, Body)

	local Refresh
	local Current = "Usuarios"
	local Tabs = {}
	local generation = 0
	local order = 0

	local function row(height, color)
		order = order + 1
		local obj = make("Frame", {
			Size = UDim2.new(1, 0, 0, height),
			BackgroundColor3 = color or card,
			BackgroundTransparency = color == false and 1 or 0,
			BorderSizePixel = 0,
			LayoutOrder = order,
		}, Body)
		return round(obj, 10)
	end

	local function wideButton(content, color, onClick)
		order = order + 1
		local obj = button(Body, content, color, { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order })
		obj.MouseButton1Click:Connect(function()
			onClick(obj)
		end)
		return obj
	end

	local function note(content)
		local holder = row(22)
		holder.BackgroundTransparency = 1
		text(holder, content, 12, soft, {
			Size = UDim2.fromScale(1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
	end

	-- Botón que pide un segundo toque antes de actuar
	local function confirmable(obj, action)
		local original = obj.Text
		local armed = false
		obj.MouseButton1Click:Connect(function()
			if not armed then
				armed = true
				obj.Text = "¿Seguro?"
				task.delay(3, function()
					if obj.Parent then
						armed = false
						obj.Text = original
					end
				end)
				return
			end
			armed = false
			obj.Text = original
			action()
		end)
	end

	local function userCard(userId, name, actionText, color, needsConfirm, action, subtitle)
		local holder = row(46)
		round(make("ImageLabel", {
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = field,
			BorderSizePixel = 0,
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150",
		}, holder), 17)
		text(holder, name, 13, white, { Position = UDim2.fromOffset(48, 7), Size = UDim2.new(1, -144, 0, 16) })
		text(holder, subtitle or ("ID: " .. userId), 11, soft, { Position = UDim2.fromOffset(48, 24), Size = UDim2.new(1, -144, 0, 14) })
		local obj = button(holder, actionText, color, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -6, 0.5, 0),
			Size = UDim2.fromOffset(86, 30),
		})
		if needsConfirm then
			confirmable(obj, action)
		else
			obj.MouseButton1Click:Connect(action)
		end
	end

	local function AdminRequest(method, path, value)
		local token = GetAdminToken()
		if not token then
			ChatBox:Log("Primero inicia sesión como admin", "warn")
			return false
		end
		local status, data = Http(method, DbUrl(path, token), value ~= nil and HttpService:JSONEncode(value) or nil)
		if status ~= 200 then
			ChatBox:Log("Error de admin " .. tostring(status), "error")
			return false
		end
		return true, data
	end

	local function Ban(userId, uid, name, reason, seconds)
		local untilMs = seconds and (NowMs() + seconds * 1000) or nil
		if not AdminRequest("PUT", "Bans/users/" .. userId, { Name = name, Reason = reason, Until = untilMs }) then
			return
		end
		if not uid then
			local ok, owner = AdminRequest("GET", "Owners/" .. userId)
			uid = ok and type(owner) == "string" and owner or nil
		end
		if uid then
			AdminRequest("PUT", "Bans/uids/" .. uid, { UserId = tostring(userId), Reason = reason, Until = untilMs })
		end
		ChatBox:Log("Baneado: " .. name, "success")
	end

	local function Warn(userId, name, title, body)
		if AdminRequest("PUT", "Warnings/" .. userId, { Title = title, Body = body, Time = NowMs() }) then
			ChatBox:Log("Advertencia enviada a " .. name, "success")
		end
	end

	-- Ventana para advertir o banear a un usuario
	local Dialog
	local function CloseDialog()
		if Dialog then
			Dialog:Destroy()
			Dialog = nil
		end
	end

	local Durations = {
		{ "10 min", 600 },
		{ "1 hora", 3600 },
		{ "1 día", 86400 },
		{ "7 días", 604800 },
		{ "30 días", 2592000 },
		{ "Siempre", nil },
	}

	local function Sanction(userId, uid, name, mode)
		if not userId then
			return
		end
		if userId == Client.UserId then
			ChatBox:Log("No puedes sancionarte a ti mismo", "warn")
			return
		end
		if not GetAdminToken() then
			ChatBox:Log("Primero inicia sesión como admin", "warn")
			return
		end
		CloseDialog()

		Dialog = make("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = dark,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 40,
		}, Root)

		text(Dialog, name, 15, white, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -56, 0, 26) })
		button(Dialog, "X", field, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 6),
			Size = UDim2.fromOffset(30, 26),
		}).MouseButton1Click:Connect(CloseDialog)

		local content = make("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 74),
			Size = UDim2.new(1, 0, 1, -74),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, Dialog)
		make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, content)
		make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, content)

		local warnTab = button(Dialog, "⚠️ Advertir", card, { Position = UDim2.fromOffset(8, 38), Size = UDim2.new(0.5, -11, 0, 30) })
		local banTab = button(Dialog, "⛔ Banear", card, { Position = UDim2.new(0.5, 3, 0, 38), Size = UDim2.new(0.5, -11, 0, 30) })

		local function show(current)
			warnTab.BackgroundColor3 = current == "warn" and accent or card
			banTab.BackgroundColor3 = current == "ban" and red or card
			for _, child in next, content:GetChildren() do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end

			if current == "warn" then
				local title = input(content, "Título", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 1 })
				local body = input(content, "Asunto", {
					Size = UDim2.new(1, 0, 0, 84),
					LayoutOrder = 2,
					TextWrapped = true,
					MultiLine = true,
				})
				button(content, "Enviar advertencia", accent, { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 3 })
					.MouseButton1Click:Connect(function()
						if title.Text == "" or body.Text == "" then
							ChatBox:Log("Escribe título y asunto", "warn")
							return
						end
						Warn(userId, name, string.sub(title.Text, 1, 60), string.sub(body.Text, 1, 300))
						CloseDialog()
					end)
				return
			end

			local reason = input(content, "Razón del ban", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 1 })
			local grid = make("Frame", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, LayoutOrder = 2 }, content)
			make("UIGridLayout", {
				CellSize = UDim2.new(1 / 3, -4, 0, 30),
				CellPadding = UDim2.fromOffset(6, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, grid)

			local selected = 2
			local options = {}
			for i, duration in next, Durations do
				options[i] = button(grid, duration[1], i == selected and accent or card, { LayoutOrder = i })
				options[i].MouseButton1Click:Connect(function()
					selected = i
					for j, option in next, options do
						option.BackgroundColor3 = j == i and accent or card
					end
				end)
			end

			local confirmBan = button(content, "Banear", red, { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 3 })
			confirmable(confirmBan, function()
				local why = string.sub(reason.Text, 1, 150)
				local seconds = Durations[selected][2]
				CloseDialog()
				Ban(userId, uid, name, why, seconds)
				if Panel.Visible then
					Refresh()
				end
			end)
		end

		warnTab.MouseButton1Click:Connect(function()
			show("warn")
		end)
		banTab.MouseButton1Click:Connect(function()
			show("ban")
		end)
		show(mode or "warn")
	end

	local function Unban(userId, name)
		local ok, uids = AdminRequest("GET", "Bans/uids")
		if ok and type(uids) == "table" then
			for uid, id in next, uids do
				local bannedId = type(id) == "table" and id.UserId or id
				if bannedId == tostring(userId) then
					AdminRequest("DELETE", "Bans/uids/" .. uid)
				end
				task.wait(0.01)
			end
		end
		if AdminRequest("DELETE", "Bans/users/" .. userId) then
			ChatBox:Log("Desbaneado: " .. tostring(name), "success")
		end
	end

	local function SanctionByName(username)
		username = string.gsub(username, "[%s@]", "")
		if username == "" then
			return
		end
		local ok, userId = pcall(Players.GetUserIdFromNameAsync, Players, username)
		if not ok then
			ChatBox:Log("No existe el usuario " .. username, "error")
			return
		end
		Sanction(userId, nil, RealName(userId, username))
	end

	local function LoginView()
		local title = row(30)
		title.BackgroundTransparency = 1
		text(title, "🔒 Acceso de administrador", 15, white, {
			Size = UDim2.fromScale(1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
		})

		order = order + 1
		local email = input(Body, "Correo", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order })
		order = order + 1
		local password = input(Body, "Contraseña", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order })

		-- La contraseña se muestra como puntos
		password.TextTransparency = 1
		local dots = text(password, "", 16, white, {
			Size = UDim2.fromScale(1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		password:GetPropertyChangedSignal("Text"):Connect(function()
			dots.Text = string.rep("•", #password.Text)
		end)

		wideButton("Iniciar sesión", green, function(obj)
			obj.Text = "Entrando..."
			local status, data = Http(
				"POST",
				"https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. API_KEY,
				HttpService:JSONEncode({ email = email.Text, password = password.Text, returnSecureToken = true })
			)
			password.Text = ""
			if status == 200 and data then
				Admin = NewSession(data, "idToken", "refreshToken", "localId")
				Refresh()
			else
				obj.Text = "Iniciar sesión"
				ChatBox:Log("Correo o contraseña incorrectos", "error")
			end
		end)
	end

	local Views = {}

	Views.Usuarios = function()
		local function searchRow(placeholder, onClick)
			local holder = row(34)
			holder.BackgroundTransparency = 1
			local box = input(holder, placeholder, { Size = UDim2.new(1, -92, 1, 0) })
			button(holder, "Sancionar", red, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, 86, 1, 0),
			}).MouseButton1Click:Connect(function()
				onClick(box.Text)
			end)
		end

		searchRow("Nombre de usuario", SanctionByName)
		searchRow("UserId", function(value)
			local id = tonumber(value)
			if id then
				Sanction(id, nil, RealName(id, tostring(id)))
			end
		end)

		note("Usuarios recientes del chat")
		local mine = generation
		local listed = {}
		for i = #Cache, 1, -1 do
			if mine ~= generation then
				return
			end
			local data = Cache[i] and Cache[i].Data
			local id = data and IdOf(data)
			if id and id > 0 and id ~= Client.UserId and data.Uid ~= ADMIN_UID and not listed[id] then
				listed[id] = true
				local name = RealName(id, data.Sender)
				if mine ~= generation then
					return
				end
				userCard(id, name, "Sancionar", red, false, function()
					Sanction(id, data.Uid, name)
				end)
				task.wait(0.01)
			end
		end
		if next(listed) == nil then
			note("Todavía no hay usuarios")
		end
	end

	Views.Baneados = function()
		local mine = generation
		local ok, users = AdminRequest("GET", "Bans/users")
		if mine ~= generation then
			return
		end
		if not ok or type(users) ~= "table" or next(users) == nil then
			note("No hay usuarios baneados")
			return
		end
		for id, name in next, users do
			if mine ~= generation then
				return
			end
			local data = type(name) == "table" and name or { Name = name }
			local status = "Permanente"
			if type(data.Until) == "number" then
				status = IsActive(data) and ("Quedan " .. Remaining(data.Until)) or "Expirado"
			end
			if type(data.Reason) == "string" and data.Reason ~= "" then
				status = status .. " · " .. data.Reason
			end
			userCard(id, tostring(data.Name), "Desbanear", green, false, function()
				Unban(id, data.Name)
				Refresh()
			end, status)
			task.wait(0.01)
		end
	end

	Views.Ajustes = function()
		note("Nombre falso (vacío = tu nombre real)")
		order = order + 1
		local aliasBox = input(Body, "Nombre falso", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order })
		aliasBox.Text = Settings.Alias
		wideButton("Guardar nombre", green, function()
			local value = string.match(aliasBox.Text, "^%s*(.-)%s*$")
			Settings.Alias = string.sub(value, 1, 24)
			aliasBox.Text = Settings.Alias
			SaveConfig()
			ChatBox:Log(Settings.Alias == "" and "Usarás tu nombre real" or ("Ahora eres " .. Settings.Alias), "success")
		end)
		local function avatarLabel()
			return "Avatar con nombre falso: " .. (Settings.AliasAvatar and "SÍ" or "NO")
		end
		wideButton(avatarLabel(), Settings.AliasAvatar and green or card, function(obj)
			Settings.AliasAvatar = not Settings.AliasAvatar
			obj.Text = avatarLabel()
			obj.BackgroundColor3 = Settings.AliasAvatar and green or card
			SaveConfig()
		end)
		wideButton("Actualizar panel", accent, function()
			Refresh()
		end)
		wideButton("Cerrar sesión de admin", field, function()
			Admin = nil
			CloseDialog()
			Refresh()
		end)
		note("Zona peligrosa")
		order = order + 1
		local wipe = button(Body, "Borrar todo el chat", red, {
			Size = UDim2.new(1, 0, 0, 34),
			LayoutOrder = order,
		})
		confirmable(wipe, function()
			if AdminRequest("DELETE", "GlobalChat") then
				Locked(function()
					table.clear(Cache)
					ChatBox:Clear()
				end)
				ChatBox:Log("Chat borrado", "success")
			end
		end)
	end

	Refresh = function()
		generation = generation + 1
		order = 0
		for _, child in next, Body:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		local logged = GetAdminToken() ~= nil
		TabBar.Visible = logged
		Body.Position = UDim2.fromOffset(0, logged and 42 or 8)
		Body.Size = UDim2.new(1, 0, 1, logged and -42 or -8)

		for name, tab in next, Tabs do
			tab.BackgroundColor3 = name == Current and accent or card
		end

		if logged then
			Views[Current]()
		else
			LoginView()
		end
	end

	for i, name in next, { "Usuarios", "Baneados", "Ajustes" } do
		Tabs[name] = button(TabBar, name, card, { Size = UDim2.new(1 / 3, -4, 1, 0), LayoutOrder = i })
		Tabs[name].MouseButton1Click:Connect(function()
			Current = name
			Refresh()
		end)
	end

	Open.MouseButton1Click:Connect(function()
		Panel.Visible = not Panel.Visible
		Open.Text = Panel.Visible and "X" or "🛡️"
		if Panel.Visible then
			ChatBox:ToggleSettings(false)
			Refresh()
		end
	end)

	local function IsAdmin()
		return Admin ~= nil
	end

	ChatBox:AddMessageAction({
		Title = "Advertir usuario",
		Section = "Solo administrador",
		Color = accent,
		Visible = function(msg) return IsAdmin() and msg.UserId ~= nil and not msg.IsOwner end,
		Callback = function(msg) Sanction(msg.UserId, msg.Uid, msg.Sender, "warn") end,
	})
	ChatBox:AddMessageAction({
		Title = "Banear usuario",
		Section = "Solo administrador",
		Color = red,
		Visible = function(msg) return IsAdmin() and msg.UserId ~= nil and not msg.IsOwner end,
		Callback = function(msg) Sanction(msg.UserId, msg.Uid, msg.Sender, "ban") end,
	})
	ChatBox:AddMessageAction({
		Title = "Borrar para todos",
		Section = "Solo administrador",
		Color = red,
		Visible = IsAdmin,
		Callback = function(msg)
			if msg.Key and AdminRequest("DELETE", "GlobalChat/" .. msg.Key) then
				for i, entry in next, Cache do
					if entry.Key == msg.Key then
						table.remove(Cache, i)
						break
					end
				end
				msg:Remove()
			end
		end,
	})
end

-- ===================== INICIO =====================
for _, source in next, Settings.Stickers do
	if IsSafeImage(source, Settings.TrustedStickers) then
		ChatBox:AddSticker(source)
	end
	task.wait(0.01)
end

ApplyStyles()

task.spawn(function()
	local lastCheck = 0
	if not Settings.ChatEnabled then
		ChatBox:SetEmptyText(CHAT_OFF_TEXT)
	end
	while Root.Parent do
		if Settings.ChatEnabled and os.clock() - lastCheck >= 5 then
			lastCheck = os.clock()
			pcall(CheckBan)
		end
		local ok, err = pcall(LoadMessages)
		if not ok then
			warn("[GlobalChat] " .. tostring(err))
		end
		task.wait(Settings.Interval)
	end
end)
