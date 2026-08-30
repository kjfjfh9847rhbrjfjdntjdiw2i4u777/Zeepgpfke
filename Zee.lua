(function()
    local _s, _err = pcall(function()
        -- [ZEE HUB] Protected Build: ZEE-HUB-113
        -- Level: ADVANCED
        if _G.__NextBaseCleanup then pcall(_G.__NextBaseCleanup) end
        local CoreGui = game:GetService(string.char(67,111,114,101,71,117,105))
        local Plots = workspace:WaitForChild(string.char(80,108,111,116,115))
        local BASE_POSITIONS = {
        	Vector3.new(-342.439, 10.399, 113.107),
        	Vector3.new(-342.439, 10.465,   6.107),
        	Vector3.new(-476.752, 10.465, 114.107),
        	Vector3.new(-476.752, 10.465,   7.107),
        	Vector3.new(-342.440, 10.464, 220.107),
        	Vector3.new(-476.752, 10.465, 221.107),
        	Vector3.new(-342.439, 10.465,-100.893),
        	Vector3.new(-476.752, 10.465, -99.893),
        }
        local MATCH_TOL = 6
        local EMPTY_TEXT = string.char(69,109,112,116,121,32,66,97,115,101)
        local ARROW = utf8.char(0x2B07)
        local function baseIndexFor(model)
        	local ok, cf = pcall(function() return (model:GetBoundingBox()) end)
        	if not ok then return nil end
        	local p, bestI, bestD = cf.Position
        	for i, bp in ipairs(BASE_POSITIONS) do
        		local dx, dz = p.X - bp.X, p.Z - bp.Z
        		local d = math.sqrt(dx * dx + dz * dz)
        		if not bestD or d < bestD then bestI, bestD = i, d end
        	end
        	return (bestD and bestD <= MATCH_TOL) and bestI or nil
        end
        local bases = {}
        local connected = {}
        local conns = {}
        local anchor = Instance.new(string.char(80,97,114,116))
        anchor.Name = string.char(95,95,78,101,120,116,66,97,115,101,65,110,99,104,111,114)
        anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
        anchor.Transparency = 1
        anchor.Size = Vector3.new(1, 1, 1)
        anchor.Parent = CoreGui
        local bb = Instance.new(string.char(66,105,108,108,98,111,97,114,100,71,117,105))
        bb.Name = string.char(78,101,120,116,66,97,115,101,66,105,108,108,98,111,97,114,100)
        bb.Adornee = anchor
        bb.Size = UDim2.fromScale(32, 13)
        bb.StudsOffset = Vector3.new(0, 10, 0)
        bb.MaxDistance = math.huge
        bb.AlwaysOnTop = true
        bb.LightInfluence = 0
        bb.Enabled = false
        bb.Parent = anchor
        local top = Instance.new(string.char(84,101,120,116,76,97,98,101,108), bb)
        top.BackgroundTransparency = 1
        top.AnchorPoint = Vector2.new(0.5, 0.5)
        top.Position = UDim2.fromScale(0.5, 0.30)
        top.Size = UDim2.fromScale(0.95, 0.50)
        top.Font = Enum.Font.GothamBlack
        top.Text = ARROW .. string.char(32,32,78,69,88,84,32,32) .. ARROW
        top.TextScaled = true
        top.TextColor3 = Color3.fromRGB(255, 60, 60)
        top.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        top.TextStrokeTransparency = 0
        local bottom = Instance.new(string.char(84,101,120,116,76,97,98,101,108), bb)
        bottom.BackgroundTransparency = 1
        bottom.AnchorPoint = Vector2.new(0.5, 0.5)
        bottom.Position = UDim2.fromScale(0.5, 0.72)
        bottom.Size = UDim2.fromScale(0.95, 0.42)
        bottom.Font = Enum.Font.GothamBlack
        bottom.Text = string.char(69,77,80,84,89,32,66,65,83,69)
        bottom.TextScaled = true
        bottom.TextColor3 = Color3.fromRGB(255, 255, 255)
        bottom.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        bottom.TextStrokeTransparency = 0
        local function isEmpty(label)
        	return (label.Text:gsub(string.char(94,37,115,43), string.char()):gsub(string.char(37,115,43,36), string.char())) == EMPTY_TEXT
        end
        local function recompute()
        	local targetIdx
        	for i = 1, #BASE_POSITIONS do
        		local b = bases[i]
        		if b and b.label and isEmpty(b.label) then targetIdx = i break end
        	end
        	if targetIdx then
        		anchor.CFrame = bases[targetIdx].cf
        		bb.Enabled = true
        	else
        		bb.Enabled = false
        	end
        end
        local function connectLabel(label)
        	if connected[label] then return end
        	connected[label] = true
        	table.insert(conns, label:GetPropertyChangedSignal(string.char(84,101,120,116)):Connect(recompute))
        end
        local function scan()
        	for _, plot in ipairs(Plots:GetChildren()) do
        		local sign  = plot:FindFirstChild(string.char(80,108,111,116,83,105,103,110))
        		local model = sign and sign:FindFirstChild(string.char(77,111,100,101,108))
        		local gui   = sign and sign:FindFirstChild(string.char(83,117,114,102,97,99,101,71,117,105))
        		local fr    = gui and gui:FindFirstChild(string.char(70,114,97,109,101))
        		local label = fr and fr:FindFirstChild(string.char(84,101,120,116,76,97,98,101,108))
        		if model and label then
        			local idx = baseIndexFor(model)
        			if idx then
        				bases[idx] = { label = label, cf = (select(1, model:GetBoundingBox())) }
        				connectLabel(label)
        			end
        		end
        	end
        	recompute()
        end
        scan()
        table.insert(conns, Plots.DescendantAdded:Connect(function(d)
        	if d:IsA(string.char(84,101,120,116,76,97,98,101,108)) then task.defer(scan) end
        end))
        table.insert(conns, Plots.ChildAdded:Connect(function() task.defer(scan) end))
        _G.__NextBaseCleanup = function()
        	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        	if anchor then anchor:Destroy() end
        	_G.__NextBaseCleanup = nil
        end
    end)
    if not _s then warn("[ZeeHub] Error:", _err) end
end)();
