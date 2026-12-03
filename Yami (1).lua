repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

  repeat
        wait()
    until game:FindFirstChild("CoreGui")
    repeat
        wait()
    until not game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("LoadingScreen")
    repeat
        wait()
    until game:IsLoaded() and (game.Players.LocalPlayer:FindFirstChild("DataLoaded"))
    function FireButton(b)
        b.Selectable = true
        game:GetService("GuiService").SelectedObject = b
        pcall(function() game:GetService("VirtualInputManager"):SendKeyEvent(true, "Return", false, game) end)
        pcall(function() game:GetService("VirtualInputManager"):SendKeyEvent(false, "Return", false, game) end)
        b.Activated:Connect(function()
            game:GetService("GuiService").SelectedObject = nil
        end)
    end
    repeat
        wait()
    until game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)")
        or (game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main"))
    local b = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)")
        or (game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main"))
    repeat
        wait()
    until b:FindFirstChild("ChooseTeam")
    repeat
        task.wait()
        pcall(function()
                FireButton(
                    game:GetService("Players").LocalPlayer.PlayerGui["Main (minimal)"].ChooseTeam.Container.Marines.Frame.TextButton
                )
                wait(1)
        end)
    until game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)")
            and (game:GetService("Players").LocalPlayer.PlayerGui["Main (minimal)"]:FindFirstChild("ChooseTeam"))
            and not game:GetService("Players").LocalPlayer.PlayerGui["Main (minimal)"]:WaitForChild("ChooseTeam").Visible
        or game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main")
            and (game:GetService("Players").LocalPlayer.PlayerGui.Main:FindFirstChild("ChooseTeam"))
            and not game:GetService("Players").LocalPlayer.PlayerGui.Main:WaitForChild("ChooseTeam").Visible
    game:GetService("GuiService").SelectedObject = nil
    repeat
        wait()
    until game:IsLoaded() and game.Players.LocalPlayer
    repeat
        wait()
    until game:FindFirstChild("CoreGui")
    wait(3)
getgenv().KurinianKey = "Kurinian-DSWCWFAQ" -- Key Pre or https://kurinian-hub.xyz/getkey
    getgenv().Config = {
        Team="Pirates",
        Fps={Cap=15},
        BlackScreen=false,
        Setup={BoostFPS=false,AttackYOffset=22,TweenSpeed=275},
        UI={Enabled=false,DimBackground=0,BlurSize=0,InventoryRefresh=30,UpdateInterval=1},
        Items={GodHuman=true,CDK=true,SkullGuitar=true,RaceV3=true,
            MM=true,PullLever=true,Saber=false,AutoRoll=false},
        Fruit={Sniper=false,BuyInShop=false,Fruit={},EatFruitStore=false},
        Fragments={Max=5000},
        Hop={Enabled=true,FarmFrag="Fruit", -- "Fruit" | "CakePrince"
            ["Hop When Near Player Farm"] =false,
            ["Hop For Dark Beard ( Skull Guitar )"]=false },
        Webhook={Url=""},
        YamiFruitFarm=true,
    }
do
    local env=getgenv()
    env.YamiMode=(env.YamiMode==nil) and true or env.YamiMode
    local defaultConfig={
        Team="Pirates",
        Fps={Cap=15},
        BlackScreen=false,
        Setup={BoostFPS=false,AttackYOffset=22,TweenSpeed=275},
        UI={Enabled=false,DimBackground=0,BlurSize=0,InventoryRefresh=30,UpdateInterval=1},
        Items={GodHuman=true,CDK=true,SkullGuitar=true,RaceV3=true,
            MM=true,PullLever=true,Saber=false,AutoRoll=false},
        Fruit={Sniper=false,BuyInShop=false,Fruit={},EatFruitStore=false},
        Fragments={Max=5000},
        Hop={Enabled=true,FarmFrag="Fruit", -- "Fruit" | "CakePrince"
            ["Hop When Near Player Farm"] =false,
            ["Hop For Dark Beard ( Skull Guitar )"]=false },
        Webhook={Url=""},
        YamiFruitFarm=true,
    }
    local function mergeConfig(defaults,user)
        if type(user)~="table" then return defaults end
        for k,v in pairs(defaults) do
            if user[k]==nil then
                user[k]=v
            elseif type(v)=="table" and type(user[k])=="table" then
                mergeConfig(v,user[k])
            end
        end
        return user
    end
    getgenv().Config=mergeConfig(defaultConfig,getgenv().Config)
    env.KaitunMovementConfig=env.KaitunMovementConfig or {Speed=getgenv().Config.Setup.TweenSpeed}
    local player=game:GetService("Players").LocalPlayer
    local fileName="Yami_"..tostring(player.UserId)..".json"
    local saved={}
    pcall(function()
        if isfile(fileName) then
            saved=game:GetService("HttpService"):JSONDecode(readfile(fileName))
        end
    end)
    local previous=env.YamiStatus
    if previous and previous.FruitConnections then
        for _,connection in ipairs(previous.FruitConnections) do connection:Disconnect() end
    end
    local status={StartedAt=os.clock(),FruitCount=math.max(0,tonumber(saved.FruitCount) or 0),
        FruitTask="Watching for fruit",LastFruit=saved.LastFruit,FileName=fileName,FruitConnections={}}
    env.YamiStatus=status
    local function saveFruitCount()
        pcall(function()
            writefile(fileName,game:GetService("HttpService"):JSONEncode({
                FruitCount=status.FruitCount,LastFruit=status.LastFruit,UpdatedAt=os.time()
            }))
        end)
        if Storage and Storage.Data then Storage.Data.YamiFruitCount=status.FruitCount end
    end
    status.SaveFruitCount=saveFruitCount
    saveFruitCount()
    local function confirmFruit(name)
        local pending=status.PendingFruit
        if not pending or name~=pending.Name then return end
        status.PendingFruit=nil
        status.FruitCount+=1
        status.LastFruit=name
        status.FruitTask="Picked up "..name
        status.FruitEventAt=os.clock()
        saveFruitCount()
    end
    status.ConfirmFruit=confirmFruit
    local function receivedFruit(tool)
        local pending=status.PendingFruit
        if not pending or not tool:IsA("Tool") or tool.Name~=pending.Name then return end
        if os.clock()-pending.StartedAt>30 then return end
        confirmFruit(tool.Name)
    end
    table.insert(status.FruitConnections,player:WaitForChild("Backpack").ChildAdded:Connect(receivedFruit))
    local function watchCharacter(character)
        table.insert(status.FruitConnections,character.ChildAdded:Connect(receivedFruit))
    end
    if player.Character then watchCharacter(player.Character) end
    table.insert(status.FruitConnections,player.CharacterAdded:Connect(watchCharacter))
end

do
    local env=getgenv()
    local player=game:GetService("Players").LocalPlayer
    if player then
        pcall(function()
            game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not env.Config.BlackScreen)
        end)
        local parent=player:WaitForChild("PlayerGui")
        if env.YamiStatus and env.YamiStatus.WaterTweens then
            for _,tween in ipairs(env.YamiStatus.WaterTweens) do tween:Cancel() end
        end
        local old=parent:FindFirstChild("YamiStatusUI")
        if old then old:Destroy() end
        local gui=Instance.new("ScreenGui")
        gui.Name="YamiStatusUI";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true
        gui.DisplayOrder=10000;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
        pcall(function() gui.ScreenInsets=Enum.ScreenInsets.None end)
        gui.Parent=parent
        local white=Color3.fromRGB(238,246,248)
        local dim=Color3.fromRGB(146,169,177)
        local accent=Color3.fromRGB(76,183,198)
        local surface=Color3.fromRGB(13,23,30)
        local cardColor=Color3.fromRGB(23,36,44)
        local function frame(name,parent,x,y,w,h,color,radius)
            local f=Instance.new("Frame")
            f.Name=name;f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h)
            f.BackgroundColor3=color;f.BorderSizePixel=0;f.Parent=parent
            f.ZIndex=parent==gui and 2 or 3
            local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,radius or 12);c.Parent=f
            return f
        end
        local function label(name,parent,x,y,w,h,size,color,bold)
            local t=Instance.new("TextLabel")
            t.Name=name;t.Position=UDim2.fromOffset(x,y);t.Size=UDim2.fromOffset(w,h)
            t.BackgroundTransparency=1;t.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
            t.TextSize=size;t.TextColor3=color;t.TextXAlignment=Enum.TextXAlignment.Left
            t.TextYAlignment=Enum.TextYAlignment.Center;t.TextWrapped=false
            t.TextTruncate=Enum.TextTruncate.AtEnd;t.ZIndex=4;t.Parent=parent
            return t
        end
        local function button(name,parent,x,y,w,h,text)
            local b=Instance.new("TextButton")
            b.Name=name;b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,h)
            b.BackgroundColor3=cardColor;b.BorderSizePixel=0;b.AutoButtonColor=true
            b.Font=Enum.Font.GothamBold;b.TextSize=12;b.TextColor3=white;b.Text=text;b.ZIndex=4;b.Parent=parent
            local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,9);c.Parent=b
            return b
        end
        if env.Config.BlackScreen then
            local black=Instance.new("Frame")
            black.Name="BlackScreen";black.Size=UDim2.fromScale(1,1)
            black.BackgroundColor3=Color3.new(0,0,0);black.BorderSizePixel=0
            black.ZIndex=0;black.Parent=gui
        end
        local taskBar=frame("TaskBar",gui,0,0,390,36,surface,11)
        taskBar.AnchorPoint=Vector2.new(.5,0);taskBar.ZIndex=2
        local taskScale=Instance.new("UIScale");taskScale.Parent=taskBar
        local taskStroke=Instance.new("UIStroke")
        taskStroke.Color=accent;taskStroke.Transparency=.65;taskStroke.Thickness=1;taskStroke.Parent=taskBar
        local taskLine=frame("Accent",taskBar,14,31,362,2,Color3.fromRGB(39,77,85),2)
        taskLine.ClipsDescendants=true
        local flow=frame("Flow",taskLine,-80,0,80,2,accent,2)
        flow.ZIndex=4
        local flowFade=Instance.new("UIGradient")
        flowFade.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,1),
            NumberSequenceKeypoint.new(.5,0),
            NumberSequenceKeypoint.new(1,1),
        })
        flowFade.Parent=flow
        local details=button("Details",taskBar,315,5,61,22,"Open")
        local taskDot=frame("TaskDot",taskBar,15,12,7,7,Color3.fromRGB(82,216,147),7)
        taskDot.ZIndex=4
        local taskText=label("Task",taskBar,29,6,278,19,13,white,true)
        taskText.Font=Enum.Font.PermanentMarker
        local subTaskText=label("SubTask",taskBar,29,27,347,16,11,dim,false)
        subTaskText.Visible=false
        local panel=frame("Dashboard",gui,0,0,540,444,surface,16)
        panel.AnchorPoint=Vector2.new(.5,0);panel.ZIndex=2
        local panelScale=Instance.new("UIScale");panelScale.Parent=panel
        local stroke=Instance.new("UIStroke")
        stroke.Color=Color3.fromRGB(66,92,102);stroke.Transparency=.55;stroke.Parent=panel
        local brand=label("Brand",panel,22,16,260,24,20,white,true);brand.Text="Yami"
        brand.Font=Enum.Font.PermanentMarker
        label("Subtitle",panel,22,42,310,17,11,dim,false).Text="Vape Hub  ·  Progress"
        local farmToggle=button("FarmToggle",panel,354,20,115,34,"Farm on")
        local collapse=button("Collapse",panel,480,20,38,34,"—")
        local divider=frame("Divider",panel,22,70,496,1,Color3.fromRGB(48,67,76),0)
        local waterColors=ColorSequence.new({
            ColorSequenceKeypoint.new(0,Color3.fromRGB(104,204,219)),
            ColorSequenceKeypoint.new(.35,Color3.fromRGB(220,250,250)),
            ColorSequenceKeypoint.new(.62,Color3.fromRGB(52,141,172)),
            ColorSequenceKeypoint.new(1,Color3.fromRGB(104,204,219)),
        })
        local waterTweens={}
        for _,target in ipairs({brand}) do
            local gradient=Instance.new("UIGradient")
            gradient.Color=waterColors;gradient.Parent=target
        end
        local flowTween=game:GetService("TweenService"):Create(flow,
            TweenInfo.new(2.8,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1,false,.3),
            {Position=UDim2.fromOffset(362,0)})
        flowTween:Play();table.insert(waterTweens,flowTween)
        local function statCard(name,x,y,caption)
            local card=frame(name,panel,x,y,242,72,cardColor,11)
            label(name.."Caption",card,15,9,210,17,10,dim,true).Text=caption
            return label(name.."Value",card,15,29,215,31,20,white,true)
        end
        local levelValue=statCard("Level",22,86,"LEVEL / SEA")
        local raceValue=statCard("Race",276,86,"RACE")
        local beliValue=statCard("Beli",22,168,"BELI")
        local fragValue=statCard("Fragments",276,168,"FRAGMENTS")
        local collection=frame("Collection",panel,22,252,496,140,cardColor,11)
        label("CollectionTitle",collection,15,10,230,18,11,dim,true).Text="Items"
        local goalRows={}
        local names={"Godhuman","Cursed Dual Katana","Soul Guitar","Race V3"}
        for i,name in ipairs(names) do
            local y=34+(i-1)*25
            label("Goal"..i,collection,15,y,310,20,12,white,false).Text=name
            local valueText=label("GoalValue"..i,collection,340,y,140,20,11,dim,true)
            valueText.TextXAlignment=Enum.TextXAlignment.Right
            goalRows[i]=valueText
        end
        local fruit=label("Fruit",panel,22,402,340,17,11,dim,false)
        local elapsed=label("Elapsed",panel,22,423,210,15,10,dim,false)
        local performance=label("Performance",panel,315,423,203,15,10,dim,false)
        performance.TextXAlignment=Enum.TextXAlignment.Right
        local function setPaused(paused)
            env.YamiPaused=paused
            farmToggle.Text=paused and "Farm off" or "Farm on"
            farmToggle.BackgroundColor3=paused and Color3.fromRGB(75,51,53) or Color3.fromRGB(33,92,105)
            farmToggle.TextColor3=paused and Color3.fromRGB(255,170,170) or white
            taskDot.BackgroundColor3=paused and Color3.fromRGB(255,170,170) or Color3.fromRGB(82,216,147)
            taskLine.BackgroundColor3=paused and Color3.fromRGB(80,55,57) or Color3.fromRGB(39,77,85)
            flow.Visible=not paused
            if paused then
                _G.ActiveMeleeQuest="YamiPaused"
                pcall(function()
                    if env.TweenController and env.TweenController.StopMovement then
                        env.TweenController.StopMovement(true)
                    end
                end)
            elseif _G.ActiveMeleeQuest=="YamiPaused" then
                _G.ActiveMeleeQuest=nil
            end
        end
        setPaused(env.YamiPaused==true)
        farmToggle.MouseButton1Click:Connect(function() setPaused(not env.YamiPaused) end)
        collapse.MouseButton1Click:Connect(function() panel.Visible=false end)
        details.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
        local function resize()
            local viewport=gui.AbsoluteSize
            if viewport.X<1 or viewport.Y<1 then viewport=Vector2.new(800,600) end
            local top=8
            taskScale.Scale=math.max(.55,math.min(1,(viewport.X-16)/390))
            taskBar.Position=UDim2.new(.5,0,0,top)
            local barHeight=taskBar.Size.Y.Offset+8
            local available=viewport.Y-top-barHeight*taskScale.Scale-16
            panelScale.Scale=math.max(.45,math.min(1,(viewport.X-24)/540,available/444))
            panel.Position=UDim2.new(.5,0,0,top+barHeight*taskScale.Scale)
        end
        resize()
        local function waitingBossTimer(mainTask, subTask)
            local origin=workspace:FindFirstChild("_WorldOrigin")
            local enemies=workspace:FindFirstChild("Enemies")
            if not origin then return nil end
            local taskName=(mainTask.." "..subTask):lower()
            for _,marker in ipairs(origin:GetChildren()) do
                local bossName=marker.Name:match("^(.-) Respawn Marker$")
                if bossName and taskName:find(bossName:lower(),1,true) then
                    local alive=false
                    if enemies then
                        for _,enemy in ipairs(enemies:GetChildren()) do
                            if enemy.Name:lower()==bossName:lower() then
                                local humanoid=enemy:FindFirstChildOfClass("Humanoid")
                                if humanoid and humanoid.Health>0 then alive=true;break end
                            end
                        end
                    end
                    if not alive then
                        local gui=marker:FindFirstChild("RespawnTimer")
                        local frame=gui and gui:FindFirstChild("Frame")
                        local timer=frame and frame:FindFirstChild("Timer")
                        local timeText=timer and timer:IsA("TextLabel") and timer.Text:gsub("<[^>]+>","") or ""
                        local minutes,seconds=timeText:match("(%d+):(%d%d)")
                        if minutes then return bossName, string.format("%02d:%02d",tonumber(minutes),tonumber(seconds)) end
                    end
                end
            end
            return nil
        end
        local status=env.YamiStatus
        status.Gui=gui
        status.WaterTweens=waterTweens
        if status.FpsConnection then status.FpsConnection:Disconnect() end
        local frames,fps,lastFpsAt=0,0,os.clock()
        status.FpsConnection=game:GetService("RunService").RenderStepped:Connect(function()
            frames+=1
            local now=os.clock()
            if now-lastFpsAt>=0.5 then
                fps=math.floor(frames/(now-lastFpsAt)+0.5)
                frames,lastFpsAt=0,now
            end
        end)
        status.Destroy=function(self)
            if self.FpsConnection then self.FpsConnection:Disconnect();self.FpsConnection=nil end
            for _,tween in ipairs(waterTweens) do tween:Cancel() end
            if self.Gui then self.Gui:Destroy() end
        end
        task.spawn(function()
            local lastInventory=0
            local lastRaceCheck=0
            local raceLevel=0
            local owned={}
            local inventoryBusy=false
            local raceBusy=false
            while gui.Parent and env.YamiStatus==status do
                resize()
                local pending=status.PendingFruit
                if pending and (os.clock()-pending.StartedAt>30
                    or (not pending.Instance:IsDescendantOf(workspace) and os.clock()-pending.StartedAt>10)) then
                    status.PendingFruit=nil
                    status.FruitTask="Watching for fruit"
                elseif not pending and status.FruitEventAt and os.clock()-status.FruitEventAt>8 then
                    status.FruitTask="Watching for fruit"
                    status.FruitEventAt=nil
                elseif not pending and status.FruitTask:find("^Collecting") then
                    status.FruitTask="Watching for fruit"
                end
                local data=player:FindFirstChild("Data")
                local function value(name)
                    local item=data and data:FindFirstChild(name)
                    return item and item.Value or "?"
                end
                local race=tostring(value("Race"))
                if not inventoryBusy and os.clock()-lastInventory>(pending and 1 or 20) then
                    lastInventory=os.clock()
                    inventoryBusy=true
                    task.spawn(function()
                    pcall(function()
                        local rs=game:GetService("ReplicatedStorage")
                        local service=rs:FindFirstChild("ItemReplicationService")
                        local ir=service and require(service)
                        local keys=service and require(service.KEYS)
                        local cfg=rs:FindFirstChild("ItemConfig") and require(rs.ItemConfig)
                        if not (ir and keys and cfg and ir.IsInitialized) then return end
                        owned={}
                        local fruitCounts={}
                        for _,key in ipairs({keys.IS_OWNED,keys.QUANTITY}) do
                            for _,item in pairs(ir:GetItems(key) or {}) do
                                if item.Value==true or (type(item.Value)=="number" and item.Value>0) then
                                    local ok,info=pcall(function() return cfg.match(item.ItemId):unwrap() end)
                                    if ok and info and info.Index then
                                        local label=tostring(info.Index.DebugLabel or "")
                                        owned[label]=true
                                        if key==keys.QUANTITY and info.Index.IdType=="PhysicalMoveset" then
                                            local clean=label:gsub("%s*%[.-%]%s*$","")
                                            local base=clean:match("^(.-)%-%1$") or clean:match("^(.-)%-") or clean
                                            fruitCounts[base]=tonumber(item.Value) or 0
                                        end
                                    end
                                end
                            end
                        end
                        local current=status.PendingFruit
                        if current and (fruitCounts[current.BaseName] or 0)>current.StoredBefore then
                            status.ConfirmFruit(current.Name)
                        end
                    end)
                    inventoryBusy=false
                    end)
                end
                local mainTask=tostring(env.CurrentMainTask or ""):gsub("^%s+", "")
                local subTask=tostring(env.CurrentSubTask or ""):gsub("^%s+", "")
                local displayTask=mainTask~="" and mainTask or (subTask~="" and subTask or "Starting...")
                if mainTask:find("Farm Level",1,true) then
                    local hud=player.PlayerGui:FindFirstChild("HUDRoot")
                    local quest=hud and hud:FindFirstChild("QuestWindow",true)
                    local title=quest and quest:FindFirstChild("Title_1",true)
                    if quest and quest.Visible and title and title:IsA("TextLabel") and title.Visible
                        and title.Text:find("Defeat",1,true) then
                        displayTask="Farm Level: "..title.Text
                    end
                end
                taskText.Text=env.YamiPaused and "Farming paused" or displayTask
                local bossName,respawn=waitingBossTimer(displayTask,subTask)
                local shownSubTask=subTask
                if respawn and not subTask:find("Respawn:",1,true)
                    and not subTask:find("RESPAWN",1,true) then
                    shownSubTask=(shownSubTask~="" and (shownSubTask.."  |  ") or "")
                        .."RESPAWN "..bossName.." "..respawn
                end
                subTaskText.Text=shownSubTask
                local hasSubTask=shownSubTask~=""
                if subTaskText.Visible~=hasSubTask then
                    subTaskText.Visible=hasSubTask
                    taskBar.Size=UDim2.fromOffset(390,hasSubTask and 52 or 36)
                    taskLine.Position=UDim2.fromOffset(14,hasSubTask and 47 or 31)
                    resize()
                end
                local sea=({[2753915549]=1,[79091703265657]=2,[4442272183]=2,[100117331123089]=3,[7449423635]=3})[game.PlaceId] or "?"
                levelValue.Text=tostring(value("Level")).."  /  SEA "..tostring(sea)
                raceValue.Text=race
                beliValue.Text=tostring(value("Beli"))
                fragValue.Text=tostring(value("Fragments"))
                if not raceBusy and os.clock()-lastRaceCheck>30 then
                    lastRaceCheck=os.clock()
                    raceBusy=true
                    task.spawn(function()
                    pcall(function()
                        raceLevel=tonumber(game.ReplicatedStorage.Remotes.CommF_:InvokeServer("getRaceLevel")) or raceLevel
                    end)
                    raceBusy=false
                    end)
                end
                local completed={owned.Godhuman==true,owned["Cursed Dual Katana"]==true,
                    owned["Skull Guitar"]==true or owned["Soul Guitar"]==true,raceLevel>=3}
                for i=1,4 do
                    local done=completed[i]
                    goalRows[i].Text=done and "Owned" or "Missing"
                    goalRows[i].TextColor3=done and Color3.fromRGB(122,224,170) or dim
                end
                fruit.Text="FRUITS "..tostring(status.FruitCount).."   "..tostring(status.FruitTask)
                    ..(status.RaceNote and "   |   "..status.RaceNote or "")
                local seconds=math.floor(os.clock()-status.StartedAt)
                elapsed.Text=string.format("SESSION %02d:%02d:%02d",seconds//3600,(seconds//60)%60,seconds%60)
                local pingOk,ping=pcall(function() return player:GetNetworkPing()*1000 end)
                performance.Text=string.format("FPS %d  |  PING %s",fps,pingOk and string.format("%dms",math.floor(ping+0.5)) or "--")
                task.wait(0.2)
            end
        end)
    end
end

do
    local previous = getgenv().KaitunTeleportQueue
    if previous and previous.Connection then previous.Connection:Disconnect() end
    getgenv().KaitunTeleportQueue = nil
end

local ok, result = pcall((function(g,u,...) local e=getgenv and getgenv() or _G; local f=e.http_request or http_request or e.request or request or (http and http.request) or (syn and syn.request); if f then local r=f({Url=u,Method=string.char(71,69,84)}); local b=r and r.Body; assert(type(b)==type(u)); local c=tonumber(r.StatusCode); assert(not c or (c>=200 and c<300),r.StatusMessage or tostring(c)); return b end; return g[string.char(72,116,116,112,71,101,116)](g,u,...) end), game, "https://raw.githubusercontent.com/tokaruun/VapeHub/refs/heads/main/kaibfver")
if not ok or result:gsub("%s+", "") ~= "0.0.1" then
	game.Players.LocalPlayer:Kick("Outdated Script")
end
-- Keep the game rendered; the optional black screen is a UI overlay.
pcall(function()
    game:GetService("RunService"):Set3dRenderingEnabled(true)
end)
-- FPS optimizer supplied by the user. Run once per client session.
do
  local previous=getgenv().FPSBoost
  if type(previous)=="table" and previous.Destroy then pcall(previous.Destroy,previous) end
  getgenv().FPSBoost=nil
  if getgenv().Config.Setup.BoostFPS == true and not getgenv()._FPSBoostHooked then
  local env = getfenv()
    local GRAY_COLOR = Color3.fromRGB(135, 135, 135)
    pcall(function()
      local setff = setfflag or (env and env.setfflag)
      if setff then
        setff("DFFlagTextureQualityOverride", "1")
        setff("FIntRenderShadowMapRes", "0")
        setff("FFlagRenderShadowIntensity", "0")
        setff("FIntRenderMultisampleSamples", "1")
        setff("FFlagRenderTerrainDecoration", "False")
        setff("FIntRenderResolutionScale", "50")
        setff("FFlagDebugDisableStreamingSkybox", "True")
        setff("FFlagAnimBlockMainThread", "False")
      end
    end)
    pcall(function()
      local set = settings and settings() or (env and env.settings and env.settings())
      if set and set.Rendering then
        set.Rendering.QualityLevel = 1
      end
    end)
    pcall(function()
      local terrain = workspace:FindFirstChildOfClass("Terrain")
      if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.WaterTransparency = 1
        terrain.Decoration = false
      end
    end)
    pcall(function()
      local lighting = game:GetService("Lighting")
      lighting.GlobalShadows = false
      lighting.FogEnd = 9e9
      lighting.FogStart = 9e9
      lighting.ShadowSoftness = 0
      lighting.EnvironmentDiffuseScale = 0
      lighting.EnvironmentSpecularScale = 0
      local function optimizeLightingChild(child)
        pcall(function()
          if child:IsA("PostEffect") or child:IsA("BloomEffect") or child:IsA("BlurEffect") or child:IsA("ColorCorrectionEffect") or child:IsA("SunRaysEffect") or child:IsA("DepthOfFieldEffect") then
            child.Enabled = false
          elseif child:IsA("Atmosphere") or child:IsA("Clouds") then
            child:Destroy()
          elseif child:IsA("Sky") then
            child.CelestialBodiesShown = true
            child.StarCount = 0
          end
        end)
      end
      for _, child in ipairs(lighting:GetChildren()) do
        optimizeLightingChild(child)
      end
      if not getgenv()._FPSLightingHooked then
        getgenv()._FPSLightingHooked = true
        lighting.ChildAdded:Connect(optimizeLightingChild)
      end
    end)
    local function ensurePortalParticles(attachment)
      if not attachment or not attachment:IsA("Attachment") then return end
      if attachment.Name == "Light" or (attachment.Parent and attachment.Parent.Name:find("Portal")) then
        for i = 1, 12 do
          local pName = "Particle_" .. i
          if not attachment:FindFirstChild(pName) then
            local pe = Instance.new("ParticleEmitter")
            pe.Name = pName
            pe.Rate = 0
            pe.Enabled = false
            pe.Transparency = NumberSequence.new(1)
            pe.Parent = attachment
          end
        end
      end
    end
    local function repairPortals()
      pcall(function()
        local wo = workspace:FindFirstChild("_WorldOrigin")
        if not wo then return end
        for _, desc in ipairs(wo:GetDescendants()) do
          if desc:IsA("Attachment") and (desc.Name == "Light" or (desc.Parent and desc.Parent.Name:find("Portal"))) then
            ensurePortalParticles(desc)
          end
        end
      end)
    end
    repairPortals()
    local fpsCfg = { ["Box Collision"] = false, ["Budget Ratio"] = 0.2, ["Burst Budget MS"] = 50, ["Burst Time"] = 3.5, ["Initial Budget MS"] = 100, ["Initial Time"] = 4, ["Debug"] = false }
    local RunService = game:GetService("RunService")
    local SMOOTH = Enum.Material.SmoothPlastic
    local BOX = Enum.CollisionFidelity.Box
    local EMPTY_SEQ = NumberSequence.new(1)
    local boxCollision = fpsCfg["Box Collision"] == true
    local budgetRatio = tonumber(fpsCfg["Budget Ratio"]) or 0.2
    local burstBudget = (tonumber(fpsCfg["Burst Budget MS"]) or 50) / 1000
    local burstTime = tonumber(fpsCfg["Burst Time"]) or 3.5
    local burstEnd = 0
    local initBudget = (tonumber(fpsCfg["Initial Budget MS"]) or 100) / 1000
    local initTime = tonumber(fpsCfg["Initial Time"]) or 4
    local debugLog = fpsCfg["Debug"] ~= false
    local initEnd, initStart, initialDone = 0, 0, false
    local doneCount, scanCount, wakeCount, wakeStart = 0, 0, 0, 0
    local function hAttachment(v)
      if v.Name == "Light" or (v.Parent and v.Parent.Name:find("Portal")) then
        ensurePortalParticles(v)
      end
    end
    local function hParticle(v)
      v.Enabled = false
      v.Rate = 0
      v.Transparency = EMPTY_SEQ
    end
    local function hTrail(v)
      v.Enabled = false
      v.Transparency = EMPTY_SEQ
    end
    local function hLight(v)
      v.Enabled = false
      v.Shadows = false
    end
    local function hEnable(v)
      if v.Enabled then v.Enabled = false end
    end
    local function hExplosion(v)
      v.BlastPressure = 0
      v.BlastRadius = 0
      pcall(function() v.Visible = false end)
    end
    local function hDecal(v)
      if v:FindFirstAncestor("BartiloPlates") then return end
      v.Transparency = 1
      if v.Texture ~= "" then v.Texture = "" end
    end
    local function hSound(v)
      if not v.Looped then return end
      if v:FindFirstAncestorOfClass("Tool") or v:FindFirstAncestorOfClass("Player") then return end
      local wo = workspace:FindFirstChild("_WorldOrigin")
      if wo and v:IsDescendantOf(wo) then return end
      v.Volume = 0
    end
    local function hPart(v)
      if v.Material ~= SMOOTH then v.Material = SMOOTH end
      if v.Reflectance ~= 0 then v.Reflectance = 0 end
      if v.CastShadow then v.CastShadow = false end
      if not v:FindFirstAncestor("BartiloPlates") and v.Color ~= GRAY_COLOR then v.Color = GRAY_COLOR end
    end
    local function hMeshPart(v)
      hPart(v)
      if v.TextureID ~= "" then v.TextureID = "" end
      if boxCollision and v.CollisionFidelity ~= BOX then v.CollisionFidelity = BOX end
      v.UsePartColor = true
    end
    local function hSpecialMesh(v)
      if v.TextureId ~= "" then v.TextureId = "" end
    end
    local function hGradient(v)
      v.Enabled = false
    end
    local handlerCache = {}
    local function resolve(v)
      if v:IsA("Attachment") then return hAttachment
      elseif v:IsA("ParticleEmitter") then return hParticle
      elseif v:IsA("Trail") or v:IsA("Beam") then return hTrail
      elseif v:IsA("Light") then return hLight
      elseif v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("Highlight") or v:IsA("PostEffect") then return hEnable
      elseif v:IsA("Explosion") then return hExplosion
      elseif v:IsA("Decal") or v:IsA("Texture") then return hDecal
      elseif v:IsA("Sound") then return hSound
      elseif v:IsA("UIGradient") then return hGradient
      elseif v:IsA("MeshPart") then return hMeshPart
      elseif v:IsA("BasePart") then return hPart
      elseif v:IsA("SpecialMesh") then return hSpecialMesh
      end
      return false
    end
    local seen = setmetatable({}, { __mode = "k" })
    local queue, qHead, qTail = {}, 1, 0
    local scanStack, scanTop = {}, 0
    local conn
    local function enqueue(v)
      if seen[v] then return end
      local cn = v.ClassName
      local h = handlerCache[cn]
      if h == nil then
        h = resolve(v)
        handlerCache[cn] = h
      end
      if h then
        seen[v] = true
        qTail = qTail + 1
        queue[qTail] = v
      end
    end
    local function frameStep(dt)
      local budget = (1 / 60) * budgetRatio
      if dt > (1 / 60) * 1.4 then budget = budget * 0.5 end
      if budget < 0.001 then budget = 0.001 end
      if budget > 0.006 then budget = 0.006 end
      local t0 = os.clock()
      if not initialDone and t0 < initEnd then
        budget = initBudget
      elseif burstBudget > 0 and t0 < burstEnd then
        budget = burstBudget
      end
      local n = 0
      while true do
        if qHead <= qTail then
          local v = queue[qHead]
          queue[qHead] = nil
          qHead = qHead + 1
          if v.Parent then
            local h = handlerCache[v.ClassName]
            if h then pcall(h, v) end
          end
          doneCount = doneCount + 1
          wakeCount = wakeCount + 1
        elseif scanTop > 0 then
          if qTail ~= 0 then qHead, qTail = 1, 0 end
          local inst = scanStack[scanTop]
          scanStack[scanTop] = nil
          scanTop = scanTop - 1
          scanCount = scanCount + 1
          local ok, kids = pcall(inst.GetChildren, inst)
          if ok then
            for k = 1, #kids do
              local c = kids[k]
              enqueue(c)
              scanTop = scanTop + 1
              scanStack[scanTop] = c
            end
          end
        else
          break
        end
        n = n + 1
        if n % 8 == 0 and os.clock() - t0 >= budget then return end
      end
      qHead, qTail = 1, 0
      if not initialDone then
        initialDone = true
        if debugLog then
          print(string.format("[FPSBoost] Xong lượt đầu: %d instance xử lý, quét %d node, %.2fs (StreamingEnabled=%s)",
            doneCount, scanCount, os.clock() - initStart, tostring(workspace.StreamingEnabled)))
        end
      elseif debugLog and wakeCount >= 200 then
        print(string.format("[FPSBoost] Đợt mới: %d instance trong %.2fs", wakeCount, os.clock() - wakeStart))
      end
      if conn then
        conn:Disconnect()
        conn = nil
      end
    end
    local function wake()
      if not conn then
        wakeCount = 0
        wakeStart = os.clock()
        burstEnd = wakeStart + burstTime
        conn = RunService.Heartbeat:Connect(frameStep)
      end
    end
    if not getgenv()._FPSBoostHooked then
      getgenv()._FPSBoostHooked = true
      workspace.DescendantAdded:Connect(function(v)
        if v.ClassName == "Attachment" then
          seen[v] = true
          pcall(hAttachment, v)
          return
        end
        enqueue(v)
        if qTail >= qHead then wake() end
      end)
      scanTop = 1
      scanStack[1] = workspace
      initStart = os.clock()
      initEnd = initStart + initTime
      wake()
    end
    task.spawn(function()
      if not getgenv()._FPSBoostGCLoop then
        getgenv()._FPSBoostGCLoop = true
        task.spawn(function()
          while true do
            task.wait(60)
            pcall(collectgarbage, "step", 200)
          end
        end)
      end
    end)
  end
end

-- Yami owns the only custom status UI.
do
    local previous = getgenv().VapeTracker
    if type(previous) == "table" and previous.Destroy then pcall(previous.Destroy, previous) end
    local player = game:GetService("Players").LocalPlayer
    local old = player and player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("VapeTrackerUI")
    if old then old:Destroy() end
    getgenv().VapeTracker = nil
end
LocalPlayer = game.Players.LocalPlayer
local LP = LocalPlayer
getgenv().AutoCakePrince = false
pcall(function()
    setmetatable(_G, {
        __newindex = function(t, k, v)
            if k == 'Stop' and v == true then
                rawset(t, k, false)
                return
            end
            rawset(t, k, v)
        end
    })
    _G.Stop = false
end)

if not getgenv()._FloatProtectHook then
    getgenv()._FloatProtectHook = true
    pcall(function()
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if (method == "Destroy" or method == "destroy") and typeof(self) == "Instance" and self.Name == "GodmaxFloat" and not getgenv()._AllowFloatDestroy then
                return nil
            end
            return oldNamecall(self, ...)
        end)
    end)
end

do
getgenv()._kaitun_attackHeight = nil  -- sẽ được set sau khi Config load
local function GetAttackHeight() return (type(getgenv()._kaitun_attackHeight) == "number" and getgenv()._kaitun_attackHeight) or 15 end
local attackHeight = 15  -- default, được update sau khi Config load
    getgenv()._KaitunScriptId = (getgenv()._KaitunScriptId or 0) + 1
    local MY_SCRIPT_ID = getgenv()._KaitunScriptId

    local oldConns = {
        "BringConnV6", "BringConnV5", "BringConnV4", "BringConn",
        "_GodmaxNoclipConn", "PlayerNoclipConn", "NoclipConnection",
        "FastAttackConnection", "_AnchorLockConn", "GrabConn"
    }
    for _, name in ipairs(oldConns) do
        if getgenv()[name] then
            pcall(function() getgenv()[name]:Disconnect() end)
            getgenv()[name] = nil
        end
    end
    -- 3. Hủy tất cả background tasks cũ
    local oldTasks = {"FA_S1", "FA_S2", "FA_S3", "_KaitunMainTask", "_MonitorTask"}
    for _, tName in ipairs(oldTasks) do
        if getgenv()[tName] then
            pcall(function() task.cancel(getgenv()[tName]) end)
            getgenv()[tName] = nil
        end
    end

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

local _env = (typeof(getgenv) == "function" and getgenv()) or _G
local getgenv = function() return _env end
_G.getgenv = getgenv

_G.statusnow = _G.statusnow or "Loading..."

-- Status data is shared with the embedded tracker.
pcall(function()
    local pg = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
    local old = pg and pg:FindFirstChild("KaitunMiniStatus")
    if old then old:Destroy() end
end)
function status(v)
    v = tostring(v or "")
    _G.statusnow = v
    local tracker = getgenv().VapeTracker
    if type(tracker)=="table" and tracker.SetStatus then
        local main = getgenv().CurrentMainTask or _G.CurrentMainTask or v
        local sub = getgenv().CurrentSubTask or _G.CurrentSubTask
        tracker:SetStatus(main, sub and sub~="" and sub or main)
    end
end

function setmilestone(id, acquired) end

_G.SetKaitunStatus = status
_G.SetKaitunMilestone = setmilestone



    -- 5. Xóa BodyMovers rác cũ trên nhân vật
    pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        local char = lp and lp.Character
        if char then
            for _, desc in ipairs(char:GetDescendants()) do
                if desc:IsA("BodyVelocity") or desc:IsA("BodyPosition") or desc:IsA("BodyGyro") or desc:IsA("AlignPosition") then
                    pcall(function() desc:Destroy() end)
                end
            end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.PlatformStand = false end
        end
    end)

    -- 6. Hủy tween đang bay dở
    pcall(function()
        if TweenInstance then TweenInstance:Cancel() end
    end)
end

getgenv()._KaitunScriptId = (getgenv()._KaitunScriptId or 0) + 1
local MY_SCRIPT_ID = getgenv()._KaitunScriptId

-- [CẤU HÌNH ĐÃ TỐI ƯU - BỎ HẾT TÍNH NĂNG THỪA, CHỈ TẬP TRUNG FARM LEVEL & GODHUMAN]


Config = getgenv().Config
if Config and Config["Block Account"] == nil then Config["Block Account"] = true end
if Config and Config.Setup then
    if Config.Setup.AttackYOffset == nil then Config.Setup.AttackYOffset = 22 end
    if Config.Setup.TweenSpeed == nil then Config.Setup.TweenSpeed = 185 end
    if Config.Setup.BypassTPThreshold == nil then Config.Setup.BypassTPThreshold = 2500 end
    getgenv().Config.BypassTPThreshold = Config.Setup.BypassTPThreshold
    getgenv()._kaitun_attackHeight = Config.Setup.AttackYOffset  -- sync attackHeight sau khi Config load
    attackHeight = getgenv()._kaitun_attackHeight  -- update local cho closure hiện tại
end
-- BlackScreen is controlled by the Yami UI overlay.
timeee = os.time()
pcall(function()
    local prompt = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 10)
    local overlay = prompt and prompt:WaitForChild("promptOverlay", 10)
    if overlay then
        local function handlePrompt(child)
            if child and child.Name == "ErrorPrompt" then
                warn("[AutoRejoin] Phat hien ErrorPrompt mat ket noi! Tu dong teleport rejoin sau 4s...")
                task.spawn(function()
                    task.wait(4)
                    local ts = game:GetService("TeleportService")
                    local lp = game.Players.LocalPlayer
                    pcall(function()
                        ts:Teleport(2753915549, lp)
                    end)
                end)
            end
        end
        overlay.ChildAdded:Connect(handlePrompt)
        for _, c in ipairs(overlay:GetChildren()) do
            handlePrompt(c)
        end
    end
end)
game:GetService("TeleportService").TeleportInitFailed:Connect(function(player, result, err)
    warn("[TeleportInitFailed] " .. tostring(result) .. ": " .. tostring(err))
end)
local LP = game.Players.LocalPlayer
local ItemRepService, ItemRepModule, ItemRepKEYS, ItemConfigModule
local function EnsureItemRep()
    if ItemRepModule and ItemRepKEYS and ItemConfigModule then return true end
    pcall(function()
        local RS = game:GetService("ReplicatedStorage")
        ItemRepService   = ItemRepService   or RS:WaitForChild("ItemReplicationService", 10)
        ItemRepModule    = ItemRepModule    or (ItemRepService and require(ItemRepService))
        ItemRepKEYS      = ItemRepKEYS      or (ItemRepService and require(ItemRepService.KEYS))
        ItemConfigModule = ItemConfigModule or require(RS:WaitForChild("ItemConfig", 10))
    end)
    return (ItemRepModule ~= nil) and (ItemRepKEYS ~= nil) and (ItemConfigModule ~= nil)
end

local function GetInventoryItems()
    local items = {}
    if not EnsureItemRep() then return items end
    local timeout = tick() + 5
    while ItemRepModule.IsInitialized ~= true and tick() < timeout do
        task.wait()
    end
    local ok, quantityItems = pcall(function()
        return ItemRepModule:GetItems(ItemRepKEYS.QUANTITY)
    end)
    if ok and quantityItems then
        for _, item in pairs(quantityItems) do
            if item.Value and item.Value > 0 then
                local nameOk, label = pcall(function()
                    return ItemConfigModule.match(item.ItemId):unwrap().Index.DebugLabel
                end)
                if nameOk and label then
                    local cleanName = label:gsub("%s*%[.-%]%s*$", "")
                    table.insert(items, {
                        Name   = cleanName,
                        Count  = item.Value,
                        ItemId = item.ItemId,
                    })
                end
            end
        end
    end
    return items
end

local function CheckItem(itemName)
    local hasItem = false
    local count = 0
    pcall(function()
        local inventory = GetInventoryItems()
        for _, item in pairs(inventory) do
            if item.Name == itemName then
                hasItem = true
                count = item.Count or 1
                break
            end
        end
    end)
    return hasItem, count
end
local function checkPullLevel()
    local pullLV = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CheckTempleDoor")
    if pullLV then
        return true
    else
        return false
    end
end


-- BEGIN HOP API V3 RUNTIME
-- Standalone Hop API v3 runtime for Yami.
do
    local env = (getgenv and getgenv()) or _G
    env.HopApiBaseUrl = env.HopApiBaseUrl or "https://deobffngu.kurinian-hub.xyz"
    env.HopCredential = env.HopCredential or "hc2.vape-kaitunv4-reader.qKxyiLpepXGRwacvJmFBVFKcEwDkBFwBRyY__YUjsII"
    env.HopReportCredential = env.HopReportCredential or "hc2.vape-kaitunv4-reporter.IhhNrp-ZQRQY3P9eJbmm5HbthvCkdCT39d4vaRYWNto"
    local function createHopApiCodec()
        -- Hop API v3: credential -> session -> opaque one-use hop ticket (30 seconds).
        local HttpService = game:GetService("HttpService")
        local config = (getgenv and getgenv()) or _G
        local Codec = {Version = 3, retryAt = 0, lastStatus = 0}
        local sessions, tokenSessions, resolved = {}, {}, {}
        local function now() return (tick or os.clock)() end
        local function validJobId(value)
            return type(value) == "string" and #value == 36 and value:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") ~= nil
        end
        local function transport(base, method, route, payload, accessToken)
            if now() < Codec.retryAt then return nil, "API rate limited; waiting" end
            Codec.lastStatus = 0
            local send = (syn and syn.request) or http_request or request or (http and http.request)
            if type(send) ~= "function" then return nil, "HTTP request unavailable" end
            local options = {Url = base .. route, Method = method, Timeout = 10,
                Headers = {["Content-Type"] = "application/json"}}
            if accessToken then options.Headers.Authorization = "Bearer " .. accessToken end
            if payload then options.Body = HttpService:JSONEncode(payload) end
            local done, ok, response = false, false, nil
            local worker = task.spawn(function() ok, response = pcall(send, options); done = true end)
            local started = now()
            while not done and now() - started < 10 do task.wait(0.05) end
            if not done then
                if type(task.cancel) == "function" then pcall(task.cancel, worker) end
                return nil, "API request timed out after 10s"
            end
            if not ok or type(response) ~= "table" then return nil, "API request failed" end
            local status = tonumber(response.StatusCode or response.status or response.Status) or 0
            Codec.lastStatus = status
            if status == 429 then
                local headers = response.Headers or response.headers or {}
                Codec.retryAt = now() + math.max(3, tonumber(headers["Retry-After"] or headers["retry-after"]) or 60)
            end
            if status ~= 200 then return nil, "API HTTP " .. tostring(status) end
            local valid, data = pcall(HttpService.JSONDecode, HttpService, response.Body or response.body)
            if not valid or type(data) ~= "table" then return nil, "Invalid API response" end
            return data
        end

        function Codec.Request(baseUrl, method, route, payload)
            if type(baseUrl) ~= "string" or not baseUrl:match("^https://") or baseUrl:find("[%s#?@]") then
                return nil, "HTTPS API URL required"
            end
            local base = baseUrl:gsub("/+$", "")
            if type(route) ~= "string" or route:sub(1, 1) ~= "/" then return nil, "Invalid API route" end
            local isReport = method == "POST" and route:match("^/api/bloxfruit/")
            local credential = isReport and (config.HopReportCredential or config.HopCredential) or config.HopCredential
            if type(credential) ~= "string" or not credential:match("^hc2%.[%w_-]+%.[%w_-]+$") then
                return nil, "Set a v2 HopCredential (and HopReportCredential for posting)"
            end
            local sessionKey = base .. "|" .. credential
            local slot = sessions[sessionKey]
            local bound = payload and payload.ticket and tokenSessions[payload.ticket]
            if bound and bound.base == base then
                slot = bound.slot
                if now() >= slot.untilAt then return nil, "Session expired; fetch a new server list" end
            elseif not slot or now() >= slot.untilAt - 15 then
                local data, err = transport(base, "POST", "/api/auth/session", {credential = credential})
                if not data then return nil, err end
                if type(data.accessToken) ~= "string" or not data.accessToken:match("^HS2%.") or tonumber(data.expiresIn) ~= 300 then
                    return nil, "Invalid session response"
                end
                slot = {token = data.accessToken, untilAt = now() + 300}
                sessions[sessionKey] = slot
            end
            local data, err = transport(base, method, route, payload, slot.token)
            if not data then
                if Codec.lastStatus == 401 then slot.untilAt = 0 end
                return nil, err
            end
            local list = data.data or data.servers
            if type(list) == "table" then
                local count = 0
                for token, old in pairs(tokenSessions) do
                    if now() >= old.untilAt then tokenSessions[token] = nil else count = count + 1 end
                end
                if count > 512 then tokenSessions = {} end
                for _, entry in ipairs(list) do
                    if type(entry) == "table" then
                        local token = entry.jobid or entry.jobId or entry.JobId or entry.joinId
                        if type(token) == "string" and #token == 48 and token:match("^HOP3%.[%w_-]+$") then
                            tokenSessions[token] = {base = base, slot = slot, placeId = tonumber(entry.placeid or entry.placeId), untilAt = now() + 30}
                        end
                    end
                end
            end
            return data
        end
        function Codec.Decode(baseUrl, token)
            if type(token) ~= "string" or #token ~= 48 or not token:match("^HOP3%.[%w_-]+$") then return nil, "Invalid v3 hop ticket; fetch a new server list" end
            if type(baseUrl) ~= "string" then return nil, "HTTPS API URL required" end
            local cached = resolved[baseUrl .. "|" .. token]
            if cached and now() < cached.untilAt then return cached.job end
            local bound = tokenSessions[token]
            if bound and now() >= bound.untilAt then return nil, "Hop ticket expired; fetch a new server list" end
            local placeId = bound and bound.placeId or tonumber(game.PlaceId)
            if not placeId or placeId <= 0 or placeId % 1 ~= 0 then return nil, "Missing PlaceId; fetch a server list first" end
            local data, err = Codec.Request(baseUrl, "POST", "/api/hop/redeem", {ticket = token, placeId = placeId})
            if not data then return nil, err end
            if not validJobId(data.jobId) or data.placeId ~= placeId then return nil, "Invalid hop response" end
            local count = 0
            for id, old in pairs(resolved) do if now() >= old.untilAt then resolved[id] = nil else count = count + 1 end end
            if count > 512 then resolved = {} end
            resolved[baseUrl .. "|" .. token] = {job = data.jobId, untilAt = now() + 30}
            return data.jobId
        end
        function Codec.Resolve(token)
            if validJobId(token) then return token end
            local base = config.HopApiBaseUrl or tostring((config.Config or {})["Full Moon API"] or "https://deobffngu.kurinian-hub.xyz"):match("^(https://[^/]+)")
            return Codec.Decode(base, token)
        end
        function Codec.Encode(baseUrl, jobId)
            return nil, "Encode retired; fetch hop tickets from the server list"
        end
        -- Each caller installs its own codec instance.
        return Codec
    end
    if type(env.JobIdCodec) ~= "table" or env.JobIdCodec.Version ~= 3 then
        env.JobIdCodec = createHopApiCodec()
    end
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

    local TeleportService = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")
    local Players = game:GetService("Players")

    Hop = {}
    getgenv().Hop = Hop

local _ge = (getgenv and getgenv()) or _G
_ge.FailedJobIds = _ge.FailedJobIds or {}
local FailedJobIds = _ge.FailedJobIds
local isHopping = false
-- The API expires entries by last report, whereas age is measured from first
-- sighting. An active event can therefore have an age well over 15 minutes.
Hop.BaseUrl = _ge.HopApiBaseUrl or "https://deobffngu.kurinian-hub.xyz"
-- Hop API v3 is initialized by the embedded runtime above.
local function createJobIdCodec() return getgenv().JobIdCodec end
local JobIdCodec = _ge.JobIdCodec and _ge.JobIdCodec.Version == 3 and _ge.JobIdCodec or createJobIdCodec()
Hop.DecodeJobId = function(token) return JobIdCodec.Decode(Hop.BaseUrl, token) end
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local function typeKeyOf(name)
    return string.lower((tostring(name):gsub("%s+", "")))
end

local function normalizePlayers(value)
    if type(value) == "number" then return value end
    return tonumber(tostring(value or ""):match("(%d+)")) or 99
end

local function ageToSeconds(age)
    local parts = {}
    for value in tostring(age or ""):gmatch("(%d+)") do
        parts[#parts + 1] = tonumber(value)
    end
    if #parts >= 3 then
        return parts[#parts - 2] * 3600 + parts[#parts - 1] * 60 + parts[#parts]
    elseif #parts == 2 then
        return parts[1] * 60 + parts[2]
    end
    return parts[1] or 0
end

local function normalizeEntry(entry)
    if type(entry) ~= "table" then return nil end
    local token = entry.jobId or entry.jobid or entry.joinId
    if type(token) ~= "string" or token == "" then return nil end
    local sea = entry.sea
    if sea ~= nil then sea = tonumber(tostring(sea):match("(%d+)")) end
    return {
        token = token,
        placeId = tonumber(entry.placeId or entry.placeid) or game.PlaceId,
        players = normalizePlayers(entry.players),
        ageSeconds = ageToSeconds(entry.age),
        sea = sea,
        moon = entry.moon,
    }
end

local function fetchServers(typeKey)
    local data, err = JobIdCodec.Request(Hop.BaseUrl, "GET", "/api/bloxfruit/" .. typeKey)
    if type(data) ~= "table" then return nil, err end
    local list = data.data or data.servers
    if type(list) ~= "table" then return nil, "Invalid server list" end
    return list
end

local function teleportTo(server)
    if server.jobId == game.JobId or FailedJobIds[server.jobId] then return false end
    local joinFailed = false
    local teleportStarted = false
    local startedConn = Players.LocalPlayer.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
            teleportStarted = true
        elseif state == Enum.TeleportState.Failed then
            joinFailed = true
            Hop.LastError="Teleport failed before joining server"
        end
    end)
    local connected, conn = pcall(function()
        return TeleportService.TeleportInitFailed:Connect(function(player, result, _, placeId)
            if player ~= Players.LocalPlayer then return end
            if placeId and tonumber(placeId) ~= tonumber(game.PlaceId) then return end
            joinFailed = true
            FailedJobIds[server.jobId] = tick()
            Hop.LastError="Teleport init failed: "..tostring(result)
            if result == Enum.TeleportResult.GameFull then warn("[Hop] Server full") end
        end)
    end)
    if not connected or not conn then startedConn:Disconnect(); return false end

    local function waitForTransition(seconds)
        local deadline = tick() + seconds
        repeat task.wait(0.25) until joinFailed or tick() >= deadline
        return teleportStarted and not joinFailed
    end

    local ok, result = pcall(function()
        local browser = game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser", 5)
        assert(browser, "Server browser unavailable")
        return browser:InvokeServer("teleport", server.jobId)
    end)
    local success = false
    if ok and result ~= false then success = waitForTransition(3) end
    if not ok then Hop.LastError="Server browser: "..tostring(result)
    elseif result == false then Hop.LastError="Server browser rejected this server"
    elseif not success and not joinFailed then Hop.LastError="Server browser did not start teleport" end
    if not success and not joinFailed and not teleportStarted then
        -- Only try a direct teleport if the browser never started one. A failed
        -- browser teleport is a rejected destination, not a reason to retry it.
        joinFailed = false
        teleportStarted = false
        local fallbackOk, fallbackError = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, server.jobId, Players.LocalPlayer)
        end)
        if fallbackOk then success = waitForTransition(5)
        else Hop.LastError="Direct teleport: "..tostring(fallbackError) end
    end
    conn:Disconnect()
    startedConn:Disconnect()
    if not success then FailedJobIds[server.jobId] = tick() end
    return success
end

-- Same place/sea, fresh servers, and only redeem tickets about to be tried.
function Hop.API(filterNames, maxPlayers, waitTime)
    if Config.Hop.Enabled == false then Hop.LastError="Server hopping disabled in Yami";return false end
    if isHopping then Hop.LastError="Another hop is in progress";return false end
    isHopping = true
    Hop.LastError=nil
    maxPlayers = tonumber(maxPlayers) or 12
    waitTime = tonumber(waitTime) or 25
    local ok, result = pcall(function()
        local typeKey = typeKeyOf(filterNames)
        local maxRetries = math.max(2, math.floor(waitTime / 5))
        for attempt = 1, maxRetries do
            local list, err = fetchServers(typeKey)
            if list then
                local currentSea = tonumber(tostring(workspace:GetAttribute("MAP") or ""):match("(%d+)"))
                local candidates = {}
                for _, entry in ipairs(list) do
                    local server = normalizeEntry(entry)
                    if server and server.placeId == tonumber(game.PlaceId)
                        and (not currentSea or not server.sea or server.sea == currentSea)
                        and server.players < maxPlayers then
                        candidates[#candidates+1] = server
                    end
                end
                -- The API age is first-seen age, not last-report age. Prefer the
                -- newest reports while retaining older active event servers.
                table.sort(candidates,function(a,b) return a.ageSeconds<b.ageSeconds end)
                Hop.LastCandidateCount=#candidates
                if #candidates==0 then Hop.LastError="No matching "..typeKey.." server" end
                -- V3 tickets expire quickly: redeem only candidates we are about to try.
                for index=1,math.min(12,#candidates) do
                    local server=candidates[index]
                    local jobId, decodeError=Hop.DecodeJobId(server.token)
                    if jobId then
                        server.jobId=jobId
                        local failedAt=FailedJobIds[jobId]
                        if failedAt and tick()-failedAt>120 then FailedJobIds[jobId]=nil end
                        if jobId~=game.JobId and not FailedJobIds[jobId] then
                            if teleportTo(server) then Hop.LastError=nil;return true end
                            Hop.LastError=Hop.LastError or ("Teleport did not start for "..typeKey)
                        end
                    elseif decodeError then
                        Hop.LastError=tostring(decodeError)
                        warn("[Hop] "..tostring(decodeError))
                    end
                end
            elseif err then
                Hop.LastError=tostring(err)
                warn("[Hop] " .. tostring(err))
                if tostring(err):find("429",1,true) or tostring(err):find("rate limited",1,true) then
                    local retryAt=tonumber(JobIdCodec.retryAt) or (tick()+30)
                    task.wait(math.max(3,math.min(120,retryAt-tick())))
                end
            end
            if attempt < maxRetries then task.wait(5) end
        end
        return false
    end)
    isHopping = false
    if not ok then Hop.LastError=tostring(result);warn("[Hop] " .. tostring(result)) end
    return ok and result == true
end

    function Hop.A(maxPlayers)
        if Config.Hop.Enabled == false then Hop.LastError="Server hopping disabled in Yami";return false end
        if isHopping or os.clock()<(Hop.NextPublicHopAt or 0) then
            Hop.LastError="Public hop cooldown or another hop in progress"
            return false
        end
        isHopping=true
        Hop.NextPublicHopAt=os.clock()+10
        maxPlayers=math.clamp(tonumber(maxPlayers) or 8,1,12)
        local ok,result=pcall(function()
            local sender=(syn and syn.request) or http_request or request or (http and http.request)
            local url="https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
            local body
            if type(sender)=="function" then
                local fetched,response=pcall(sender,{Url=url,Method="GET",Headers={Accept="application/json"}})
                if fetched and type(response)=="table" then
                    local code=tonumber(response.StatusCode or response.Status)
                    if code==200 then body=response.Body
                    else
                        Hop.LastError="Public server list HTTP "..tostring(code or "unknown")
                        if code==429 then
                            local headers=response.Headers or {}
                            Hop.NextPublicHopAt=os.clock()+math.clamp(tonumber(headers["Retry-After"] or headers["retry-after"]) or 30,10,120)
                        end
                    end
                else Hop.LastError="Public server request failed" end
            else
                local fetched,value=pcall(game.HttpGet,game,url)
                if fetched then body=value else Hop.LastError=tostring(value) end
            end
            if type(body)=="string" then
                local decoded,data=pcall(HttpService.JSONDecode,HttpService,body)
                if decoded and type(data)=="table" and type(data.data)=="table" then
                    local attempts=0
                    for _,server in ipairs(data.data) do
                        local count=tonumber(server.playing)
                        local capacity=tonumber(server.maxPlayers) or 12
                        local blocked=getgenv().KaitunSameKeyBlockedServers
                        local skip=Config._FarmLevelHopActive and type(blocked)=="table"
                            and (tonumber(blocked[server.id]) or 0)>os.time()
                        if not skip and type(server.id)=="string" and server.id~=game.JobId
                            and not FailedJobIds[server.id] and count and count>0
                            and count<=maxPlayers and count<capacity then
                            attempts+=1
                            if teleportTo({jobId=server.id}) then Hop.LastError=nil;return true end
                            if attempts>=5 then break end
                        end
                    end
                else Hop.LastError="Invalid public server list" end
            end
            local browser=game:GetService("ReplicatedStorage"):FindFirstChild("__ServerBrowser")
            if browser then
                for page=1,3 do
                    local fetched,servers=pcall(browser.InvokeServer,browser,page)
                    if fetched and type(servers)=="table" then
                        for id,entry in pairs(servers) do
                            local count=type(entry)=="table" and tonumber(entry.Count)
                            if type(id)=="string" and id~=game.JobId and not FailedJobIds[id]
                                and count and count>0 and count<=maxPlayers and count<12 then
                                if teleportTo({jobId=id}) then Hop.LastError=nil;return true end
                            end
                        end
                    end
                end
            end
            Hop.LastError=Hop.LastError or "No matching public server"
            return false
        end)
        isHopping=false
        if not ok then Hop.LastError=tostring(result) end
        return ok and result==true
    end
    function a()
    for b, _ in next, require(game.ReplicatedStorage.GuideModule).Data do if b == "QuestData" then return true end end
    return false
end

function c()
    if a() then for d, _ in next, require(game.ReplicatedStorage.GuideModule).Data.QuestData.Task do return d end end
end

function e()
    local f = {}
    if a() then for g, _ in next, require(game.ReplicatedStorage.GuideModule).Data.QuestData.Task do table.insert(f, g) end end
    return f
end
    local SeaIndex , Sea
    SeaIndexes = {"Main", "Dressrosa", "Zou"}
    if workspace:GetAttribute("MAP") and workspace:GetAttribute("MAP") == "Sea1" then
        Sea = 'Main'
        SeaIndex = 1
    elseif workspace:GetAttribute("MAP") and workspace:GetAttribute("MAP") == "Sea2"  then
        Sea = "Dressrosa"
        SeaIndex = 2
    elseif workspace:GetAttribute("MAP") and workspace:GetAttribute("MAP") == "Sea3" then
        Sea = "Zou"
        SeaIndex = 3
    else
        -- MAP attribute không xác định, fallback Sea1
        Sea = "Main"
        SeaIndex = 1
        warn("[KaitunBloxFruit] MAP attribute không xác định: " .. tostring(workspace:GetAttribute("MAP")) .. " - fallback Sea1")
    end
    local function GetTripleQuest()
        local i = game.Players.LocalPlayer.Data.Level.Value
        if SeaIndex == 1 and i >= 700 then i = 699 end
        if SeaIndex == 2 and i >= 1500 then i = 1499 end
        
        local j, k, l
        local m = 0
            for n, o in pairs(require(game.ReplicatedStorage.Quests)) do
                for p, q in pairs(o) do
                    for r, _ in pairs(q.Task) do
                        -- Blacklist mob quest: Gladiator. Prisoner + Dangerous Prisoner GIU
                        -- lai de farm bang cach nhan quest truc tiep o NPC (khong bypass).
                        local _rname, _qid = tostring(r), tostring(n)
                        if _rname == "Military Soldiers" then _rname = "Military Soldier" end
                        local _blackMob = _rname == "Gladiator"
                        if i >= q.LevelReq and q.LevelReq >= m and q.Task[r] > 1 and not table.find({"BartiloQuest", "Trainees", "MarineQuest", "CitizenQuest"}, _qid)
                            and not _blackMob then
                            if _rname ~= "Factory Staff" then
                                m, j, k, l = q.LevelReq, n, _rname, p
                            end
                        end
                    end
                end
            end
        return {
            NameMonster = k,
            NameQuest = j,
            ID = l,
            LevelReq = m
        }
    end
task.spawn(function()
    setfpscap(getgenv().Config.Fps.Cap)
end)
    local J = {'Task1', 'Task2', "Currencies", 'Melees', 'LiveTime', 'DebugLine'}
    local W = {Instances = {}}
    local K = true
    local a = false
    local h = game.Players.LocalPlayer
    -- Quest methods below use this table; the UI no longer requires Fluent.
    local J = {}
    function alert(a, h)
       print(a)
       print(h)
    end
    OldSessionTime = isfile('.tdif-' .. game.Players.LocalPlayer.Name) and tonumber(readfile(".tdif-" .. game.Players.LocalPlayer.Name)) or 0
repeat
	wait()
until game:FindFirstChild("CoreGui")
repeat
	wait()
until not game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("LoadingScreen")
repeat
	wait()
until game:IsLoaded() and (game.Players.LocalPlayer:FindFirstChild("DataLoaded"))
    repeat
        task.wait()
        game.ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", "Marines")
    until game.Players.LocalPlayer.Character
    repeat wait() until game.Players.LocalPlayer.Character
repeat
	wait()
until game:IsLoaded() and game.Players.LocalPlayer
repeat
	wait()
until game:FindFirstChild("CoreGui")
    repeat task.wait(0.2) until game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    repeat task.wait(0.2) until game.Players.LocalPlayer:FindFirstChild("Data") and game.Players.LocalPlayer.Data:FindFirstChild("Level") and game.Players.LocalPlayer.Data.Level.Value > 0
    spawn(function()
        game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild('NewIslandLOD', 9999):Destroy()
        game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild('IslandLOD', 9999):Destroy()
    end)
    local J = {'RawConstants', "Utilly", "QuestManager", 'SpawnRegionLoader', 'TweenController', "AttackController", 'CombatController', 'FunctionsHandler', "Hooks", "Debug", "Hop", "Storage"}
    StartTick = tick()
    local J = "BacKyhub/Blox_Fruit/Assets/"
    function ConvertTo(Type, Data) return Type.new(Data.x, Data.y, Data.z) end
    SkipPlayer = true
    function LockAimPositionTo(LockedPosition)
    getgenv().LastestLockDate = os.time()
    getgenv().LockPosition = ConvertTo(CFrame, LockedPosition)
    end

    ScriptStorage = {IsInitalized = false, PlayerData = {}, Melees = {}, CurrentMeleeData = {}, Enemies = {}, Tools = {}, Backpack = {}, ReservedFruits = {}, Connections = {LocalPlayer = {}}, Task = {}, Tracebacks = {}, TaskController = {}, TracebackUpdater = {}, Interface = W, NPCs = {}, Map = {}}
    Players = game.Players
    LocalPlayer = Players.LocalPlayer
    Character = Players.LocalPlayer.Character
    Humanoid = Character:WaitForChild('Humanoid')
    HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
    PlayerGui = LocalPlayer:WaitForChild('PlayerGui', 10)
    Lighting = game:GetService('Lighting')
    Services = {}
    setmetatable(Services, {__index = function(J, J) return game:GetService(J) end})
    setmetatable(ScriptStorage.Enemies, {__index = function(J, J) return Services.Workspace.Enemies:FindFirstChild(J) end})
    setmetatable(ScriptStorage.Map, {__index = function(J, J) return Services.Workspace.Map:FindFirstChild(J) or Services.Workspace:FindFirstChild(J) end})
    setmetatable(ScriptStorage.Tools, {__index = function(J, J) return LocalPlayer.Character:FindFirstChild(J) or LocalPlayer.Backpack:FindFirstChild(J) end})
    setmetatable(ScriptStorage.NPCs, {__index = function(_, name)
        if not name then return end
        local world = workspace:FindFirstChild("NPCs")
        local replicated = game:GetService("ReplicatedStorage")
        local stored = replicated:FindFirstChild("NPCs")
        return (world and world:FindFirstChild(name)) or workspace:FindFirstChild(name)
            or (stored and stored:FindFirstChild(name)) or replicated:FindFirstChild(name)
    end})
    function CreateTraceback(J, W) table.insert(ScriptStorage.Tracebacks, (GetCurrentDateTime() .. ' ( ' .. DispTime(os.time() - os.time(), true) .. ' ) after execution | ' .. J .. " | " .. W)) end
    Remotes = {}
    BindedMeleeNPCNames = {BlackLeg = 'Dark Step Teacher', Electro = "Mad Scientist", FishmanKarate = "Water Kung-fu Teacher", DragonClaw = "Sabi", Superhuman = "Martial Arts Master", DeathStep = "Phoeyu, the Reformed", SharkmanKarate = 'Sharkman Teacher', DragonTalon = "Uzoth", ElectricClaw = 'Previous Hero', Godhuman = "Ancient Monk", SanguineArt = "Shafi"}
    local MeleeSea2Only = {}
    local MeleeNPCFallbacks = {
        [1] = {
            BlackLeg = CFrame.new(-983.617981, 12.4499969, 3990.46289),
            Electro = CFrame.new(-211.5, 356.5, -5938.8),
            FishmanKarate = CFrame.new(61122.65234375, 18.4974422454834, 1569.3997802734375),
        },
        [2] = {
            BlackLeg = CFrame.new(-4787, 36, -4789),
            Electro = CFrame.new(-4866.15039, 33.9298477, -4767.10254),
            FishmanKarate = CFrame.new(-4957.67041, 35.9498367, -4665.59961),
            DragonClaw = CFrame.new(699.028992, 185.660995, 654.89502),
            Superhuman = CFrame.new(1375, 247, -5187),
            DeathStep = CFrame.new(6354, 297, -6767),
            SharkmanKarate = CFrame.new(-2604, 239, -10315),
        },
        [3] = {
            DragonClaw = CFrame.new(-4981.16211, 370.010986, -3208.33887),
            Superhuman = CFrame.new(-5004.72119140625, 370.42333984375, -3198.915283203125),
            ElectricClaw = CFrame.new(-10371, 331, -10131),
            DragonTalon = CFrame.new(5661, 1210, 863),
            Godhuman = CFrame.new(-2880, 44, -10140),
        },
    }
    MeleesTable = {"Black Leg", 'Electro', "Fishman Karate", "Dragon Claw", "Superhuman", 'Death Step', 'Electric Claw', 'Sharkman Karate', 'Dragon Talon', "Godhuman", "SanguineArt"}
    
    function GetMeleeNPC(meleeNameOrId)
        if not meleeNameOrId then return nil end
        local npcName = BindedMeleeNPCNames and BindedMeleeNPCNames[meleeNameOrId]
        if not npcName then
            local clean = string.lower(tostring(meleeNameOrId)):gsub("[^%w]", "")
            for id, name in pairs(BindedMeleeNPCNames or {}) do
                if string.lower(id):gsub("[^%w]", "") == clean or string.lower(name):gsub("[^%w]", "") == clean then
                    npcName = name
                    break
                end
            end
        end
        if not npcName then return nil end
        if workspace:FindFirstChild("NPCs") and workspace.NPCs:FindFirstChild(npcName) then
            return workspace.NPCs[npcName], npcName
        end
        local worldNpc = workspace:FindFirstChild(npcName)
        if worldNpc and (worldNpc:IsA("Model") or worldNpc:IsA("BasePart")) then
            return worldNpc, npcName
        end
        if game:GetService("ReplicatedStorage"):FindFirstChild("NPCs") and game.ReplicatedStorage.NPCs:FindFirstChild(npcName) then
            return game.ReplicatedStorage.NPCs[npcName], npcName
        end
        local replicatedNpc = game:GetService("ReplicatedStorage"):FindFirstChild(npcName)
        if replicatedNpc and (replicatedNpc:IsA("Model") or replicatedNpc:IsA("BasePart")) then
            return replicatedNpc, npcName
        end
        getgenv().__KaitunNPCFallback = getgenv().__KaitunNPCFallback or {}
        local cache=getgenv().__KaitunNPCFallback
        local entry=cache[npcName]
        if entry and os.clock()<entry.untilAt then
            if entry.object and entry.object.Parent then return entry.object,npcName end
            if not entry.object then return nil,npcName end
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name == npcName and (obj:IsA("Model") or obj:IsA("BasePart")) then
                cache[npcName]={object=obj,untilAt=os.clock()+2}
                return obj, npcName
            end
        end
        cache[npcName]={untilAt=os.clock()+2}
        return nil, npcName
    end

    function GetNPCPosition(npcObj)
        if not npcObj then return nil end
        if npcObj:IsA("BasePart") then return npcObj.CFrame end
        if npcObj:FindFirstChild("HumanoidRootPart") then return npcObj.HumanoidRootPart.CFrame end
        if npcObj:FindFirstChild("Head") then return npcObj.Head.CFrame end
        if npcObj.PrimaryPart then return npcObj.PrimaryPart.CFrame end
        local ok, cf = pcall(function() return npcObj:GetPivot() end)
        if ok and cf then return cf end
        if npcObj.WorldPivot then return npcObj.WorldPivot end
        return nil
    end

    function TweenToMeleeNPC(meleeIdOrName)
        local cleanId = tostring(meleeIdOrName or ""):gsub("%s+", "")
        if SeaIndex == 3 and MeleeSea2Only[cleanId] then
            SetTask("MainTask", "Melee | Traveling to Sea 2 for " .. cleanId)
            pcall(function() Services.ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelDressrosa") end)
            task.wait(5)
            return false
        end
        local npcObj, npcName = GetMeleeNPC(meleeIdOrName)
        local npcCF = npcObj and GetNPCPosition(npcObj)
        if not npcCF then
            local seaFallbacks = MeleeNPCFallbacks and MeleeNPCFallbacks[SeaIndex]
            npcCF = seaFallbacks and seaFallbacks[cleanId]
        end
        if not npcCF then
            print("[ Debug ] Cannot find NPC for melee:", meleeIdOrName, "NPC Name:", npcName)
            return false
        end
        local priorMeleeQuest = _G.ActiveMeleeQuest
        if not priorMeleeQuest then
            _G.ActiveMeleeQuest = "Buying " .. tostring(meleeIdOrName)
        end
        pcall(function()
            if J and J.AbandonQuest then J.AbandonQuest() end
            Services.ReplicatedStorage.Remotes.CommF_:InvokeServer("AbandonQuest")
        end)
        local targetCF = (typeof(npcCF) == "CFrame" and npcCF or CFrame.new(npcCF)) + Vector3.new(0, 3, 0)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local initDist = hrp and (hrp.Position - targetCF.Position).Magnitude or 5000
        local timeout = os.clock() + math.max(65, (initDist / 150) + 15)
        while os.clock() < timeout do
            local curHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not curHrp then break end
            local liveObj = GetMeleeNPC(meleeIdOrName)
            local liveCF = liveObj and GetNPCPosition(liveObj)
            if liveCF then
                targetCF = (typeof(liveCF) == "CFrame" and liveCF or CFrame.new(liveCF)) + Vector3.new(0, 3, 0)
            end
            local dist = (curHrp.Position - targetCF.Position).Magnitude
            if dist <= 18 then
                task.wait(0.3)
                if not priorMeleeQuest then _G.ActiveMeleeQuest = nil end
                return true
            end
            if TweenController and TweenController.Create then
                TweenController.Create(targetCF)
            end
            task.wait(0.2)
        end
        if not priorMeleeQuest then _G.ActiveMeleeQuest = nil end
        local finalHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        return finalHrp and (finalHrp.Position - targetCF.Position).Magnitude <= 25
    end

    local J = {}
    setmetatable(Remotes, {__index = function(W, W)
        if W ~= 'CommF_' then
            return Services.ReplicatedStorage.Remotes[W]
        end
        local W = {InvokeServer = function(a, ...)
            local arg1, arg2, arg3 = ...
            if type(arg1) == "string" then
                local meleeId = nil
                if string.find(arg1, "Buy") == 1 and not arg2 then
                    meleeId = string.gsub(arg1, "Buy", "")
                elseif arg1 == "BlackbeardReward" and arg2 == "DragonClaw" and arg3 == "2" then
                    meleeId = "DragonClaw"
                end
                if meleeId and BindedMeleeNPCNames and BindedMeleeNPCNames[meleeId] then
                    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local npcObj = GetMeleeNPC(meleeId)
                    local npcCF = npcObj and GetNPCPosition(npcObj)
                    local dist = (hrp and npcCF) and (hrp.Position - (typeof(npcCF) == "CFrame" and npcCF.Position or npcCF)).Magnitude or 9999
                    if dist > 25 then
                        local arrived = TweenToMeleeNPC(meleeId)
                        if not arrived then return nil end
                    end
                end
                if arg1 == "BuyElectro" and not arg2 then
                    pcall(function()
                        Services.ReplicatedStorage.Remotes.CommF_:InvokeServer("ElectroQuestState")
                        task.wait(0.2)
                        Services.ReplicatedStorage.Remotes.CommF_:InvokeServer("ElectroQuestState")
                        task.wait(0.2)
                        Services.ReplicatedStorage.Remotes.CommF_:InvokeServer("AcceptElectroQuest")
                        task.wait(0.2)
                        Services.ReplicatedStorage.Remotes.CommF_:InvokeServer("DeliverLightningBolt")
                    end)
                    task.wait(0.2)
                end
            end
            return Services.ReplicatedStorage.Remotes.CommF_:InvokeServer(...)
        end}
        return W
    end})

    Tasks = {}
    function AwaitUntilPlayerLoaded(W, a)
        repeat task.wait() until W.Character and W.Character:FindFirstChildOfClass("Humanoid")
        repeat task.wait() until W.Character and W.Character:FindFirstChildOfClass("Humanoid") and W.Character.Humanoid.Health > 0
    end
    function AddPoint()
        local stats = {}
        for _, stat in ipairs(LocalPlayer.Data.Stats:GetChildren()) do
            local lv = stat and stat:FindFirstChild('Level')
            if lv then stats[stat.Name] = lv.Value end
        end
        local defense = stats.Defense or 0
        local melee = stats.Melee or 0
        local level = ScriptStorage.PlayerData.Level or 0
        local target
        if melee < MaxLevel then
            target = 'Melee'
        elseif defense < MaxLevel then
            target = 'Defense'
        else
            target = 'Sword'
        end
        Remotes.CommF_:InvokeServer("AddPoint", target, 999)
    end
function RefreshPlayerData()
    pcall(function()
        if LocalPlayer and LocalPlayer:FindFirstChild("Data") then
            ScriptStorage.Connections = ScriptStorage.Connections or {}
            ScriptStorage.Connections.PlayerData = ScriptStorage.Connections.PlayerData or {}
            for _, data in ipairs(LocalPlayer.Data:GetChildren()) do
                pcall(function() ScriptStorage.PlayerData[data.Name] = data.Value end)
                if not ScriptStorage.Connections.PlayerData[data.Name] then
                    ScriptStorage.Connections.PlayerData[data.Name] = data.Changed:Connect(function(v)
                        ScriptStorage.PlayerData[data.Name] = v
                    end)
                end
            end
        end
    end)
end
    -- KHONG luu/do file cache melee nua: check thang tu tool + inventory/server moi lan
    function SaveMeleeCache() end
    function RefreshRace()
        ScriptStorage.PlayerData.RaceLevel = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("getRaceLevel")
    end
    function RefreshInventory()
        ScriptStorage.Backpack2 = {}
        for _, item in ipairs(GetInventoryItems()) do ScriptStorage.Backpack2[item.Name] = item end
        ScriptStorage.Backpack = ScriptStorage.Backpack2
    end
    function SyncMeleeMasteryFromInventory()
        pcall(function()
            local RS = game:GetService("ReplicatedStorage")
            local IRS = RS:FindFirstChild("ItemReplicationService")
            local IC = RS:FindFirstChild("ItemConfig")
            if not IRS or not IC then return end
            local repModule = require(IRS)
            local itemConfig = require(IC)
            local LP = game.Players.LocalPlayer
            local cache = repModule._UserCache and repModule._UserCache[LP.UserId]
            if not cache then return end
            local masteryItems = cache:GetItems("Mastery")
            if not masteryItems then return end
            for _, item in pairs(masteryItems) do
                if item and item.ItemId then
                    local mVal = tonumber(item.Value) or 0
                    local matchOk, data = pcall(function() return itemConfig.match(item.ItemId):unwrap() end)
                    if matchOk and data and data.Index and data.Index.DebugLabel then
                        local label = tostring(data.Index.DebugLabel):gsub("%s*%[.-%]%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
                        for _, mName in ipairs(MeleesTable or {}) do
                            if string.lower(label) == string.lower(mName) or string.lower(label):gsub("[^%w]", "") == string.lower(mName):gsub("[^%w]", "") then
                                ScriptStorage.Melees[mName] = math.max(ScriptStorage.Melees[mName] or 0, mVal)
                            end
                        end
                        if label:find("Water Kung") or label:find("Fishman") then
                            ScriptStorage.Melees["Fishman Karate"] = math.max(ScriptStorage.Melees["Fishman Karate"] or 0, mVal)
                        elseif label:find("Dragon Breath") or label:find("Dragon Claw") then
                            ScriptStorage.Melees["Dragon Claw"] = math.max(ScriptStorage.Melees["Dragon Claw"] or 0, mVal)
                        elseif label:find("Dark Step") or label:find("Black Leg") then
                            ScriptStorage.Melees["Black Leg"] = math.max(ScriptStorage.Melees["Black Leg"] or 0, mVal)
                        elseif label:find("Death Step") then
                            ScriptStorage.Melees["Death Step"] = math.max(ScriptStorage.Melees["Death Step"] or 0, mVal)
                        elseif label:find("Superhuman") then
                            ScriptStorage.Melees["Superhuman"] = math.max(ScriptStorage.Melees["Superhuman"] or 0, mVal)
                        elseif label:find("Electric Claw") then
                            ScriptStorage.Melees["Electric Claw"] = math.max(ScriptStorage.Melees["Electric Claw"] or 0, mVal)
                        elseif label:find("Electric") or label:find("Electro") then
                            ScriptStorage.Melees["Electro"] = math.max(ScriptStorage.Melees["Electro"] or 0, mVal)
                        end
                    end
                end
            end
            SaveMeleeCache()
        end)
    end

    function GetServerMasteryByName(styleName)
        local val = nil
        pcall(function()
            local RS = game:GetService("ReplicatedStorage")
            local IRS = RS:FindFirstChild("ItemReplicationService")
            local IC = RS:FindFirstChild("ItemConfig")
            if not IRS or not IC then return end
            local repModule = require(IRS)
            local itemConfig = require(IC)
            local masteryItems = nil
            local keysMod = IRS:FindFirstChild("KEYS") and require(IRS.KEYS)
            local mkey = keysMod and (keysMod.MASTERY or keysMod.Mastery)
            if mkey then
                local ok, res = pcall(function() return repModule:GetItems(mkey) end)
                if ok then masteryItems = res end
            end
            if not masteryItems then
                local cache = repModule._UserCache and repModule._UserCache[game.Players.LocalPlayer.UserId]
                masteryItems = cache and cache:GetItems("Mastery")
            end
            if not masteryItems then return end
            local want = string.lower(tostring(styleName)):gsub("[^%w]", "")
            for _, item in pairs(masteryItems) do
                if item and item.ItemId then
                    local ok, data = pcall(function() return itemConfig.match(item.ItemId):unwrap() end)
                    if ok and data and data.Index and data.Index.DebugLabel then
                        local label = tostring(data.Index.DebugLabel)
                        local norm = string.lower(label):gsub("[^%w]", "")
                        local isMatch = (norm == want or string.find(label, styleName, 1, true))
                        if not isMatch and styleName == "Electro" and (norm == "electric" or (label:find("Electric") and not label:find("Electric Claw"))) then
                            isMatch = true
                        elseif not isMatch and styleName == "Black Leg" and (norm == "darkstep" or label:find("Dark Step")) then
                            isMatch = true
                        elseif not isMatch and styleName == "Fishman Karate" and (norm == "waterkungfu" or label:find("Water Kung")) then
                            isMatch = true
                        elseif not isMatch and styleName == "Dragon Claw" and (norm == "dragonbreath" or label:find("Dragon Breath")) then
                            isMatch = true
                        end
                        if isMatch then
                            local v = tonumber(item.Value) or 0
                            if not val or v > val then val = v end
                        end
                    end
                end
            end
        end)
        return val
    end

    function GetTrueMastery(styleName)
        local best = ScriptStorage.Melees[styleName] or 0
        pcall(function()
            local LP = game.Players.LocalPlayer
            for _, cont in ipairs({ LP.Character, LP:FindFirstChild("Backpack") }) do
                if cont then
                    for _, t in ipairs(cont:GetChildren()) do
                        if t:IsA("Tool") and t.Name ~= "Tool" and CombatController and CombatController.MeleeInternalName and CombatController.MeleeInternalName(t.Name) == styleName then
                            local lv = t:FindFirstChild("Level")
                            local v = lv and tonumber(lv.Value) or nil
                            if v and v > best then best = v end
                        end
                    end
                end
            end
        end)
        local sv = GetServerMasteryByName(styleName)
        if sv and sv > best then best = sv end
        if best > (ScriptStorage.Melees[styleName] or 0) then
            ScriptStorage.Melees[styleName] = best
        end
        return best
    end

    function ResearchMoves(W)
        ScriptStorage.Backpack = {}
        local LP = game.Players.LocalPlayer
        local ok, Items = pcall(function() return require(game.ReplicatedStorage.ItemReplicationService)._UserCache[LP.UserId] end)
        if not ok or not Items then
            for item, item in Remotes.CommF_:InvokeServer('getInventory') do ScriptStorage.Backpack[item.Name] = item end
            return
        end
        local Q = Items:GetItems("Quantity")
        local M = Items:GetItems("Mastery")
        local C = require(game.ReplicatedStorage.ItemConfig)
        local W_combat = require(game.ReplicatedStorage.Modules.CombatUtil)
        local mas = {}
        if M then for _, v in pairs(M) do mas[v.ItemId] = v.Value end end
        local function clean(s) return s:gsub(" %[.-%]", "") end
        for _, v in pairs(Q) do
            local id, qt = v.ItemId, v.Value
            local ty, dn = "?", ""
            pcall(function()
                local c = C.match(id):unwrap()
                if c and c.Index then ty = c.Index.IdType; dn = c.Index.DebugLabel end
            end)
            local name = clean(dn)
            if name ~= "" then
                ScriptStorage.Backpack[name] = {Name = name, Count = qt, ItemId = id}
                if ty == "Moveset" or ty == "PhysicalMoveset" then
                    local md = mas[id]
                    if md then
                        local wd = W_combat:GetWeaponData(name)
                        if wd then ScriptStorage.Melees[name] = md end
                    end
                end
            end
        end
        SyncMeleeMasteryFromInventory()
    end
-- Status channel duy nhat: SetKaitunStatus (tach rieng MainTask & SubTask, chong trung lap chuoi)
SetTask = function(kind, text)
    text = tostring(text or "")
    local isMain = (kind == "Main" or kind == "MainTask")

    if isMain then
        if getgenv().CurrentMainTask ~= text then
            getgenv().CurrentSubTask = ""
            _G.CurrentSubTask = ""
        end
        getgenv().CurrentMainTask = text
        _G.CurrentMainTask = text
    else
        getgenv().CurrentSubTask = text
        _G.CurrentSubTask = text
    end

    local main = tostring(getgenv().CurrentMainTask or _G.CurrentMainTask or "")
    local sub = tostring(getgenv().CurrentSubTask or _G.CurrentSubTask or "")

    local display = ""
    if main ~= "" and sub ~= "" and sub ~= main then
        display = main .. " | " .. sub
    elseif main ~= "" then
        display = main
    else
        display = sub
    end
    getgenv().CurrentTask = display
    _G.CurrentTask = display
    local tracker = getgenv().VapeTracker
    if type(tracker)=="table" and tracker.SetStatus then
        tracker:SetStatus(main, sub~="" and sub or main)
    end

    task.defer(function()
        pcall(function()
            if _G.SetKaitunStatus then
                _G.SetKaitunStatus(display)
            end
        end)
    end)
end
getgenv().SetTask = SetTask
Report = function(a)
    print(a)
end
    function ResearchMoves(moveTool)
        if moveTool and tostring(moveTool) == 'V' then
            if ScriptStorage.Connections.BurstCheck then
                ScriptStorage.Connections.BurstCheck:Disconnect()
                task.wait(1)
            end
            print('[ Debug ] Registering burst', moveTool)
            ScriptStorage.Connections.BurstCheck = moveTool.Cooldown:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if EnablingBurstDebounce and os.time() - EnablingBurstDebounce < 10 then return end
                local barWidth = moveTool.Cooldown.AbsoluteSize.X
                if barWidth < 3 then
                    EnablingBurstDebounce = os.time()
                    task.wait(5)
                    SendKey('V', 0)
                end
            end)
        end
    end
    function CheckMeleeBurstMove(meleeTool)
        if meleeTool.Name == "Black Leg" or meleeTool.Name == "Death Step" then
            local skillFrame = PlayerGui.Main.Skills:WaitForChild(meleeTool.Name, 9)
            ResearchMoves(skillFrame:WaitForChild("V"))
        end
    end
    function RefreshMelees(returnOnly)
        local line = ''
        for meleeName, meleeLevel in ScriptStorage.Melees do line = line .. meleeName .. ": " .. meleeLevel .. " " end
        line = line == '' and '[0]' or line
        if returnOnly then return line end
    end
    function ReconcileMeleeCache()
        for _, meleeName in MeleesTable do
            local tool = ScriptStorage.Tools[meleeName]
            if tool then MeleeCheck(tool) end
        end
    end
    -- Trái đang cho task vay (raid / Trevor) sẽ không bị tự cất lại vào kho
    -- Dùng bảng + TTL để 2 task vay cùng lúc không xoá lượt giữ của nhau
    function IsFruitReserved(fruitId)
        local expireAt = fruitId and ScriptStorage.ReservedFruits[fruitId]
        if not expireAt then return false end
        if os.clock() > expireAt then
            ScriptStorage.ReservedFruits[fruitId] = nil
            return false
        end
        return true
    end
    function ReserveFruit(fruitId, ttl)
        if not fruitId then return end
        ScriptStorage.ReservedFruits[fruitId] = os.clock() + (ttl or 60)
    end
    function GetFruitId(tool)
        local eatRemote = tool and tool:FindFirstChild("EatRemote", true)
        return eatRemote and eatRemote.Parent:GetAttribute("OriginalName") or nil
    end
    -- Cất mọi trái không còn được giữ, kể cả trái sót lại khi task lỗi giữa đường
    function StoreLooseFruits()
        local char = LocalPlayer.Character
        local held = char and char:FindFirstChildOfClass("Tool")
        if held and not IsFruitReserved(GetFruitId(held)) and GetFruitId(held) then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum:UnequipTools() end) end
        end
        task.wait(0.1)
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if not bp then return end
        for _, item in ipairs(bp:GetChildren()) do
            local fruitId = GetFruitId(item)
            if fruitId and not IsFruitReserved(fruitId) then
                pcall(function()
                    game.ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", fruitId, item)
                end)
            end
        end
    end
    function ReleaseFruit(fruitId)
        if fruitId then
            ScriptStorage.ReservedFruits[fruitId] = nil
        else
            table.clear(ScriptStorage.ReservedFruits)
        end
        task.spawn(StoreLooseFruits)
    end
    -- Equip theo OriginalName vì FruitIdToName sai với id nhiều gạch (T-Rex-T-Rex...)
    function EquipFruitById(fruitId, timeout)
        local deadline = os.clock() + (timeout or 5)
        repeat
            task.wait(0.1)
        local bp = LocalPlayer:FindFirstChild("Backpack")
            for _, item in ipairs(bp and bp:GetChildren() or {}) do
                if GetFruitId(item) == fruitId then
                    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        hum:EquipTool(item)
                        return true
                    end
                end
            end
            task.wait(0.2)
        until os.clock() > deadline
        return false
    end
    function MeleeCheck(tool)
        if tool and typeof(tool) == "Instance" and tool:IsA("Tool") then
            if tool.ToolTip == "Melee" or tool.Name == "Combat" then
                if tool.Name == "Combat" then
                    local beli = ScriptStorage.PlayerData.Beli or (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Beli") and LocalPlayer.Data.Beli.Value) or 0
                    if beli >= 150000 or (ScriptStorage.Melees["Black Leg"] or 0) > 0 or ScriptStorage.Tools["Black Leg"] then
                        if CombatController and CombatController.StopCombat then
                            CombatController.StopCombat()
                        end
                    end
                    return
                end
                local levelValue = tool:WaitForChild('Level', 5)
                if not levelValue then return end
                if ScriptStorage.Connections.Melees then ScriptStorage.Connections.Melees:Disconnect() end
                ScriptStorage.CurrentMeleeData.Name = tool.Name
                pcall(function() ScriptStorage.Connections.Melees:Destroy() end)
                ScriptStorage.Connections.Melees = levelValue.Changed:Connect(function(newValue)
                    ScriptStorage.Melees[tool.Name] = newValue
                    RefreshMelees()
                    SaveMeleeCache()
                    -- Chỉ chuyển style nếu KHÔNG PHẢI Godhuman và còn style khác dưới 400 cần cày
                    if tool.Name ~= "Godhuman" and newValue >= 400 then
                        if ScriptStorage.FarmingMelee and ScriptStorage.FarmingMelee ~= tool.Name then
                            if CombatController and CombatController.StopCombat then
                                CombatController.StopCombat()
                            end
                        end
                    end
                end)
                ScriptStorage.Melees[tool.Name] = levelValue.Value
                RefreshMelees()
                SaveMeleeCache()
            elseif GetFruitId(tool) then
                task.spawn(StoreLooseFruits)
            end
        end
    end
    MeleeCheck(LocalPlayer.Character:FindFirstChildOfClass('Tool'))
    RefreshPlayerData()
    function RegisterLocalPlayerEventsConnection()
        task.spawn(function()
            task.wait(6)
            if LocalPlayer.Character:FindFirstChild('HasBuso') then return end
            Remotes.CommF_:InvokeServer("Buso")
        end)
        for W, W in ScriptStorage.Connections.LocalPlayer do pcall(function() W:Disconnect() end) end
        AwaitUntilPlayerLoaded(LocalPlayer)
        LocalPlayer:SetAttribute("IsAvailable", true)
        ScriptStorage.Connections.LocalPlayer["HealthCheck"] = LocalPlayer.Character:WaitForChild("Humanoid"):GetPropertyChangedSignal("Health"):Connect(function()
            local W = LocalPlayer.Character.Humanoid.Health
            LocalPlayer:SetAttribute("IsAvailable", W > 10)
            ScriptStorage.LocalPlayerHealth = W
        end)
        local bp = LocalPlayer:WaitForChild("Backpack")
        ScriptStorage.Connections.LocalPlayer['Melee'] = LocalPlayer.Character.ChildAdded:Connect(MeleeCheck)
        ScriptStorage.Connections.LocalPlayer['Fruit'] = bp.ChildAdded:Connect(MeleeCheck)
        for _, c in ipairs(bp:GetChildren()) do MeleeCheck(c) end
        LastIdleCheck = os.time()
        ScriptStorage.Connections.LocalPlayer.PositionChecker = LocalPlayer.Character.HumanoidRootPart:GetPropertyChangedSignal('CFrame'):Connect(function()
            if os.time() == LastIdleCheck then return end
            LastIdleCheck = os.time()
            if oldPos then
                if (LocalPlayer.Character.HumanoidRootPart.CFrame.p - oldPos).magnitude < 2 then return end
            end
            oldPos = (LocalPlayer.Character.HumanoidRootPart.CFrame.p)
            LastIdling = os.time()
        end)
        local W = LocalPlayer.Data:WaitForChild('Points')
        ScriptStorage.Connections.LocalPlayer.PointConnection = W:GetPropertyChangedSignal('Value'):Connect(function()
            local W = LocalPlayer.Data:WaitForChild('Points')
            if OldPointValue == W then return end
            OldPointValue = W
            AddPoint()
        end)
    end
    RegisterLocalPlayerEventsConnection(LocalPlayer)
    game.Players.LocalPlayer.CharacterAdded:Connect(function(W)
        print('[ Debug ] re-registering events')
        RegisterLocalPlayerEventsConnection(LocalPlayer)
    end)
    task.spawn(function()
        task.wait(3)
        if LocalPlayer.Character:FindFirstChild("HasBuso") then return end
        Remotes.CommF_:InvokeServer("Buso")
    end)
    MeleesTable = {"Black Leg", 'Electro', "Fishman Karate", "Dragon Claw", "Superhuman", 'Death Step', 'Electric Claw', 'Sharkman Karate', 'Dragon Talon', "Godhuman", "SanguineArt"}
    MeleesId = {'BlackLeg', "Electro", 'FishmanKarate', "DragonClaw", "Superhuman", 'DeathStep', "ElectricClaw", "SharkmanKarate", 'DragonTalon', 'Godhuman', "SanguineArt"}
    MeleePrices = {["Black Leg"] = {Price = {Beli = 150000}, Id = "BlackLeg", NextLevelRequirement = 400, position = CFrame.new(), Requirements = function() return true end, Buy = function(W) return BuyMelee("BlackLeg", W, 'Dark Step Teacher') end}, ['Electro'] = {Price = {Beli = 500000}, Id = 'Electro', NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee('Electro', W, "Mad Scientist") end}, ['Fishman Karate'] = {Price = {Beli = 750000}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee('FishmanKarate', W, 'Water Kung-fu Teacher') end}, ['Dragon Claw'] = {Price = {Fragments = 1500}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee("DragonClaw", W, "Sabi") end}, ["Superhuman"] = {Price = {Beli = 3000000}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee("Superhuman", W, "Martial Arts Master") end}, ["Death Step"] = {Price = {Beli = 2500000, Fragments = 5000}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee("DeathStep", W, "Phoeyu, the Reformed") end}, ['Sharkman Karate'] = {Price = {Beli = 2500000, Fragments = 5000}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee('SharkmanKarate', W, 'Sharkman Teacher') end}, ['Electric Claw'] = {Price = {Beli = 3000000, Fragments = 5000}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee("ElectricClaw", W, 'Previous Hero') end}, ['Dragon Talon'] = {Price = {Beli = 3000000, Fragments = 5000}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee("DragonTalon", W, 'Uzoth') end}, ["Godhuman"] = {Price = {Beli = 5000000, Fragments = 5000}, NextLevelRequirement = 400, Requirements = function() return true end, Buy = function(W) return BuyMelee("Godhuman", W, 'Ancient Monk') end}}
    GodhumanMaterials = {['Fish Tail'] = {20, 3, {"Fishman Raider", "Fishman Captain"}, {'DeepForestIsland3', 1, 1775, 'Turtle Adventure Quest Giver'}}, ['Dragon Scale'] = {10, 3, {"Dragon Crew Warrior", "Dragon Crew Archer"}, {'DragonCrewQuest', 1, 1575, 'Dragon Crew Quest Giver'}}, ["Magma Ore"] = {20, 2, {'Magma Ninja'}, {"FireSideQuest", 1, 1100, "Fire Quest Giver"}}, ["Mystic Droplet"] = {10, 2, {'Sea Soldier', 'Water Fighter'}, {'ForgottenQuest', 2, 1425, 'Forgotten Quest Giver'}}}
    local TasksOrderSea1 = {
        "ExpRedeem",
        "SecondSeaPuzzle",
        "MeleesController",
        "LevelFarm",
        "Saber",
        "BossesTask",
    }
    local TasksOrderSea2 = {
        "ExpRedeem",
        "ColosseumPuzzle",
        "Trevor",
        "ThirdSeaPuzzle",
        "UtillyItemsActivitation",
        "SpecialBossesTask",
        "BossesTask",
        "RaidController",
        "EvoRace",
        "MeleesController",
        "LevelFarm",
    }
    local TasksOrderSea3 = {
        "ExpRedeem",
        "UtillyItemsActivitation",
        "Tushita",
        "Yama",
        "CursedDualKatana",
        "SoulGuitar",
        "MirrorAndValk",
        "PullLever",
        "BossesTask",
        "SpecialBossesTask",
        "PirateRaid",
        "KataFragTask",
        "RaidController",
        "EvoRace",
        "MeleesController",
        "LevelFarm",
    }
    TasksOrder = (SeaIndex == 1 and TasksOrderSea1) or (SeaIndex == 2 and TasksOrderSea2) or TasksOrderSea3
    MaxLevel = 2800
    placeId = game.PlaceId
    Portals = ({{Vector3.new(-7894.6201171875, 5545.49169921875, -380.246346191406), Vector3.new(-4607.82275390625, 872.5422973632812, -1667.556884765625), Vector3.new(61163.8515625, 11.759522438049316, 1819.7841796875), Vector3.new(3876.280517578125, 35.10614013671875, -1939.3201904296875)}, {Vector3.new(-288.46246337890625, 306.130615234375, 597.9988403320312), Vector3.new(2284.912109375, 15.152046203613281, 905.48291015625), Vector3.new(923.21252441406, 126.9760055542, 32852.83203125), Vector3.new(-6508.5581054688, 89.034996032715, -132.83953857422)}, {}})[SeaIndex]
    local BossesOrderSea1 = {
        "The Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral",
        "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper",
        "Thunder God", "Cyborg", "Saber Expert"
    }
    local BossesOrderSea2 = {
        "Awakened Ice Admiral", "Tide Keeper", "Don Swan"
    }
    local BossesOrderSea3 = {
        "Dough King", "rip_indra True Form", "rip_indra", " of the Skies", "Cake Prince"
    }
    BossesOrder = (SeaIndex == 1 and BossesOrderSea1) or (SeaIndex == 2 and BossesOrderSea2) or BossesOrderSea3
    BossesOrderLevel = {
        ['Awakened Ice Admiral'] = 700, ['Tide Keeper'] = 700, ['Don Swan'] = 1100,
        ["Cake Prince"] = 1500, ["Dough King"] = 1500, ['Soul Reaper'] = 1500, ['Tyrant of the Skies'] = 1550,
        ["The Gorilla King"] = 20, ["Bobby"] = 55, ["The Saw"] = 100, ["Yeti"] = 105,
        ["Mob Leader"] = 120, ["Vice Admiral"] = 130, ["Warden"] = 220, ["Chief Warden"] = 230,
        ["Swan"] = 240, ["Saber Expert"] = 200, ["Magma Admiral"] = 350, ["Fishman Lord"] = 425,
        ["Wysper"] = 500, ["Thunder God"] = 575, ["Cyborg"] = 675
    }
    BossesOrderWL = {
        ['Cake Prince'] = 1500, ["Dough King"] = 1500, ["Awakened Ice Admiral"] = 700,
        ['Tide Keeper'] = 700, ['Don Swan'] = 1100, ['Tyrant of the Skies'] = 1550
    }
    SpecialBossesOrder = {["Core"] = 700, ['Darkbeard'] = 700}
    BlankTablets = {"Segment6", 'Segment2', 'Segment8', "Segment9", 'Segment5'}
    Trophy = {["Segment1"] = "Trophy1", ["Segment3"] = "Trophy2", ['Segment4'] = "Trophy3", ['Segment7'] = "Trophy4", ["Segment10"] = "Trophy5"}
    Pipes = {['Part1'] = 'Really black', ['Part2'] = 'Really black', ["Part3"] = "Dusty Rose", ['Part4'] = "Storm blue", ['Part5'] = 'Really black', ['Part6'] = "Parsley green", ["Part7"] = 'Really black', ["Part8"] = "Dusty Rose", ["Part9"] = 'Really black', ['Part10'] = 'Storm blue'}
    function CheckIsPlayerAlive(W) W = W or LocalPlayer; return W and W.Character and W.Character.Humanoid and W.Character.HumanoidRootPart and W.Character.Head and W.Character.Humanoid.Health > 0 end
    function ConvertTo(W, a)
        if not a then return nil end
        local ok, converted = pcall(function()
            if typeof(a) == "Instance" and a:IsA("BasePart") then
                a = a.Position
            end
            return W.new(a.X, a.Y, a.Z)
        end)
        return ok and converted or nil
    end
    local function nearr(a)
        if not game.Players.LocalPlayer.Character or not game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            return false
        end
        local alovuoivuoi = game.Players.LocalPlayer.Character.HumanoidRootPart.Position
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= game.Players.LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local distance = (player.Character.HumanoidRootPart.Position - alovuoivuoi).Magnitude
                if distance <= a then
                    return true
                end
            end
        end
        return false
    end
    function CaculateDistance(W, a)
        if not W then return math.huge end
        if not a then
            local character = game.Players.LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root then return math.huge end
            a = root.CFrame
        end
        local h, X = ConvertTo(Vector3, W), ConvertTo(Vector3, a)
        if not h or not X then return math.huge end
        return (h - X).Magnitude
    end
    function DispTime(W, a)
        W = tonumber(W)
        if not W then return "[err]" end
        local h = math.floor(W / 86400)
        local X = math.floor(math.fmod(W, 86400) / 3600)
        local w = math.floor(math.fmod(W, 3600) / 60)
        local D = math.floor(math.fmod(W, 60))
        if a then return (h .. "day, " .. X .. "hrs, " .. w .. "min, " .. D .. 'sec.') end
        return (h .. 'day, ' .. X .. "hrs.")
    end
    function GetCurrentDateTime()
        local W = os.date("*t")
        local a = W.hour
        local h = W.min
        local X = W.day
        local w = W.month
        local D = W.year
        local y = W.wday
        local W = string.format('%02d:%02d ', a, h)
        local a = {'Sun', "Mon", 'Tue', "Wed", 'Thu', "Fri", 'Sat'}
        local h = a[y]
        local a = {"Jan", "Feb", "Mar", 'Apr', "May", 'Jun', "Jul", 'Aug', 'Sep', "Oct", 'Nov', "Dec"}
        local y = a[w]
        local a = string.format('%s, %s %d %d', h, y, X, D)
        return W .. a
    end
    function RandomArguments(...) local W = {...}; return W[math.random(0, #W)] end
    function RoundVector3Down(W) return Vector3.new(math.floor(W.X / 10) * 10, math.floor(W.Y / 10) * 10, math.floor(W.Z / 10) * 10) end
    local W = 30
    lastChange = tick()
    CaculateCircreDirection = function(a)
        if W > 50000 then W = 60 end
        W = W + ((tick() - lastChange) > .4 and 80 or 0)
        if tick() - lastChange > .4 then lastChange = tick() end
        local h = a + Vector3.new(math.cos(math.rad(W)) * 40, 0, math.sin(math.rad(W)) * 40)
        return CFrame.new(RoundVector3Down(h.p))
    end
    function GetMonAsSortedRange()
        local W = {}
        if Services.Workspace:FindFirstChild("Enemies") then
            for _, a in ipairs(Services.Workspace.Enemies:GetChildren()) do
                if a and a:IsA("Model") and a:FindFirstChildOfClass('Humanoid') and a:FindFirstChild("HumanoidRootPart") and a.Humanoid.Health > 0 and a:IsDescendantOf(workspace) and a.HumanoidRootPart.Position.Magnitude > 100 and a.HumanoidRootPart.Position.Y > -3500 then
                    table.insert(W, a)
                end
            end
        end
        table.sort(W, function(a, h) return CaculateDistance(a.HumanoidRootPart.CFrame) < CaculateDistance(h.HumanoidRootPart.CFrame) end)
        return W
    end
    function GetMeleeIdByName(W) for a, h in MeleesTable do if h == W then return MeleesId[a] end end end
    function getpos(W)
        for a, a in game:GetService("ReplicatedStorage").NPCs:GetChildren() do if a.Name == W then return a.HumanoidRootPart.CFrame end end
        for a, a in workspace.NPCs:GetChildren() do if a.Name == W then return a.HumanoidRootPart.CFrame end end
    end
    function BuyMelee(W, a)
        if W == "DragonClaw" then
            if a then
                local res = Remotes.CommF_:InvokeServer("BlackbeardReward", 'DragonClaw', '1')
                if type(res) == 'number' and not table.find(J, W) then table.insert(J, W) end
                return res == 1
            end
            -- Interceptor CommF_ sẽ tự tween tới Sabi trước khi gửi remote
            return Remotes.CommF_:InvokeServer('BlackbeardReward', "DragonClaw", '2')
        end
        if W == "Electro" then
            if a then
                local res = Remotes.CommF_:InvokeServer('BuyElectro', true)
                if type(res) == 'number' and not table.find(J, W) then table.insert(J, W) end
                return res == 1
            end
            pcall(function()
                Remotes.CommF_:InvokeServer("ElectroQuestState")
                task.wait(0.2)
                Remotes.CommF_:InvokeServer("ElectroQuestState")
                task.wait(0.2)
                Remotes.CommF_:InvokeServer("AcceptElectroQuest")
                task.wait(0.2)
                Remotes.CommF_:InvokeServer("DeliverLightningBolt")
            end)
            task.wait(0.2)
            return Remotes.CommF_:InvokeServer("BuyElectro")
        end
        if a then
            local res = Remotes.CommF_:InvokeServer('Buy' .. W, true)
            print("Response_", res == 1, typeof(res))
            if type(res) == 'number' and not table.find(J, W) then table.insert(J, W) end
            return res == 1
        end
        -- Interceptor CommF_ sẽ tự tween tới NPC trước khi gửi remote
        return Remotes.CommF_:InvokeServer("Buy" .. W)
    end
    function SendKey(J, W)
        (function()
            game:GetService("VirtualInputManager"):SendKeyEvent(true, J, false, game)
            task.wait(W)
            game:GetService('VirtualInputManager'):SendKeyEvent(false, J, false, game)
        end)()
    end
    function FruitIdToName(J)
        local W = string.match(J, "((%u)[^%-]+)$")
        return W .. ' Fruit'
    end
    function Split(J, W)
        if W == nil then W = "%s" end
        local a = {}
        for h in string.gmatch(J, '([^' .. W .. ']+)') do table.insert(a, h) end
        return a
    end
    function FruitNameToId(J)
        local W = Split(J)[1]
        return W .. '-' .. W
    end
    local J = {CurrentLevel = 2, DoubleQuest = true, CurrentQuests = {}, BlacklistedQuestIds = {BartiloQuest = 1, CitizenQuest = 1, Trainees = 1, MarineQuest = 1, ImpelQuest = 1}}
    getgenv().J = J
    repeat task.wait() until game.Players.LocalPlayer.DataLoaded and ScriptStorage
    J.Quests = require(game.ReplicatedStorage.Quests)
    function J.Set(W, a, h) W[a] = h end
    function J.RefreshQuest(W)
        W = (type(W) == "table" and W) or J
        local timeout = os.time()
        while not ScriptStorage.PlayerData.Level do
            task.wait(0.5)
            if os.time() - timeout > 10 then break end
        end
        local currentLevel = ScriptStorage.PlayerData.Level or (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Level") and LocalPlayer.Data.Level.Value) or 1
        local effectiveLevel = currentLevel
        if SeaIndex == 1 and effectiveLevel >= 700 then effectiveLevel = 699 end
        if SeaIndex == 2 and effectiveLevel >= 1500 then effectiveLevel = 1499 end
        local highestReq = 0
        local matchedQuest = nil
        local allQuests = require(game.ReplicatedStorage.Quests)
        for qId, qEntries in pairs(allQuests) do
            if not J.BlacklistedQuestIds[qId] and qEntries[1] and qEntries[1].LevelReq then
                if qEntries[1].LevelReq >= highestReq and qEntries[1].LevelReq <= effectiveLevel then
                    highestReq = qEntries[1].LevelReq
                    matchedQuest = qEntries
                    W.CurrentQuestId = qId
                    if currentLevel >= 1500 and SeaIndex == 2 and qId == 'ForgottenQuest' then break end
                    -- BYPASS FACTORY STAFF: Don't pick Factory Staff
                    if qEntries[1].NameMonster == "Factory Staff" or (qEntries[1].Task and qEntries[1].Task["Factory Staff"]) then
                        matchedQuest = nil
                    end
                end
            end
        end
        if not matchedQuest then return end
        local questCopy = {}
        for idx, entry in ipairs(matchedQuest) do
            local hasSingleTask = false
            local isFactoryStaff = false
            for taskName, taskCount in pairs(entry.Task or {}) do
                if taskCount == 1 then hasSingleTask = true end
                if tostring(taskName) == "Factory Staff" or tostring(entry.Name) == "Factory Staff" then
                    isFactoryStaff = true
                end
            end
            -- Bỏ qua hoàn toàn Factory Staff theo yêu cầu Kovak
            if not isFactoryStaff and (not hasSingleTask or idx == 1) then
                table.insert(questCopy, entry)
            end
        end
        if #questCopy == 0 then questCopy = matchedQuest end
        local targetReq = questCopy[#questCopy] and questCopy[#questCopy].LevelReq
        
        pcall(function()
            local npcList = require(game.ReplicatedStorage.GuideModule).Data.NPCList
            for npcObj, data in pairs(npcList) do
                if data.Levels then
                    for _, lvl in ipairs(data.Levels) do
                        if lvl == targetReq then
                            if typeof(npcObj) == "Instance" then
                                W.CurrentNpc = (npcObj:IsA("BasePart") and npcObj.CFrame) or (npcObj:IsA("Model") and npcObj:GetPivot()) or (npcObj.PrimaryPart and npcObj.PrimaryPart.CFrame)
                            elseif typeof(npcObj) == "CFrame" then
                                W.CurrentNpc = npcObj
                            elseif npcObj and npcObj.CFrame then
                                W.CurrentNpc = npcObj.CFrame
                            end
                        end
                    end
                end
            end
        end)
        W.CurrentQuests = questCopy
    end
    function J.GetCurrentQuest(W)
        local a = W.CurrentQuests[W.CurrentLevel] and W.CurrentQuests[W.CurrentLevel].LevelReq <= ScriptStorage.PlayerData.Level and W.CurrentLevel or 1
        for h in W.CurrentQuests[a].Task do return h, W.CurrentNpc, W.CurrentQuestId, a, W.CurrentQuests[a].Name end
    end
    function J.MarkAsCompleted(W)
        local slots = W.MaxSlots or 3
        W.CurrentLevel = (W.CurrentLevel % slots) + 1
    end
    J.MaxSlots = 3  -- triple quest
    function J.AbandonQuest()
        print('Abandon Quest')
        if CombatController and CombatController.StopCombat then
            CombatController.StopCombat()
        end
        pcall(function()
            if TweenController and TweenController.StopMovement then
                TweenController.StopMovement()
            end
            if TweenInstance then
                pcall(function() TweenInstance:Cancel() end)
            end
            TweenInstance = nil
            CurrentTweenTarget = nil
            LastTweenCreate = 0
            local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Velocity = Vector3.zero
                hrp.RotVelocity = Vector3.zero
            end
        end)
        pcall(function()
            Remotes.CommF_:InvokeServer("AbandonQuest")
        end)
        pcall(function()
            if CombatController then
                CombatController._fixedAnchorPos = nil
                CombatController._lastMobTarget = nil
                CombatController._lastTweenTarget = nil
                CombatController._lastTweenTime = 0
            end
            getgenv().KaitunMismatchCount = nil
        end)
    end

    local function isQuestTitleLine(t)
        if type(t) ~= "string" then return false end
        return t:match("^%s*[Dd][Ee][Ff][Ee][Aa][Tt]%s+%d") ~= nil
            or t:match("^%s*Đánh%s+bại%s+%d") ~= nil
    end

    local function cleanMobQuestName(rawText)
        if not rawText or rawText == "" then return nil end
        local s = tostring(rawText)
        s = s:gsub("^%s*[Dd][Ee][Ff][Ee][Aa][Tt]%s*%d*%s*", "")
            :gsub("^%s*Đánh%s+bại%s*%d*%s*", "")
            :gsub("%s*%(%d*%s*/%s*%d*%)%s*$", "")
            :gsub("%s*%d+%s*/%s*%d+%s*$", "")
        s = s:gsub("^%s+", ""):gsub("%s+$", "")
        if s == "" then return nil end
        if s:find("Swan Hải Tặc", 1, true) then
            return "Swan Pirate"
        end
        if s:find("[\128-\255]") then
            local qd = GetTripleQuest and GetTripleQuest()
            if qd and qd.NameMonster and qd.NameMonster ~= "" then
                return qd.NameMonster
            end
            if J and J.GetCurrentQuest then
                local qMob = J:GetCurrentQuest()
                if qMob and qMob ~= "" then return qMob end
            end
        end
        -- Viết tắt trên UI TrackedQuestFrame của Blox Fruits: "Mil. Soldier", "Mil. Spy"
        s = s:gsub("^[Mm]il%.?%s*[Ss]oldier.*", "Military Soldier")
        s = s:gsub("^[Mm]il%.?%s*[Ss]py.*", "Military Spy")
        if s == "Military Soldiers" then
            return "Military Soldier"
        end
        if s:sub(-1) == "s" and s:sub(-2) ~= "ss" then
            local sing = s:sub(1, -2)
            if (workspace:FindFirstChild("Enemies") and workspace.Enemies:FindFirstChild(sing))
                or (ScriptStorage and ScriptStorage.MobRegions and (ScriptStorage.MobRegions[sing] or ScriptStorage.MobRegions[sing .. " [Lv. "]))
                or (CombatController and CombatController.ResolveMobKey and CombatController.ResolveMobKey(sing) ~= sing) then
                return sing
            end
        end
        return s
    end

    function ParseCurrentQuest()
        local lp = game.Players.LocalPlayer
        local pg = lp and lp:FindFirstChild("PlayerGui")
        if not pg then return nil, nil, 0, 0 end
        
        -- Update 30 TrackedQuestFrame
        local tqf = pg:FindFirstChild("TrackedQuestFrame")
        if tqf and tqf.Enabled and tqf:FindFirstChild("Frame") then
            local desc = tqf.Frame:FindFirstChild("description")
            local descText = (desc and desc.Text ~= "" and desc.Text) or nil
            local header = tqf.Frame:FindFirstChild("header")
            local textLabel = header and header:FindFirstChild("textLabel")
            local fullTitle = (textLabel and textLabel.Text) or descText or ""
            local mobName = nil
            -- Header chứa tên đầy đủ: "Defeat 7 Military Soldiers", ưu tiên extract trước
            if isQuestTitleLine(fullTitle) then
                mobName = cleanMobQuestName(fullTitle)
            end
            if not mobName and descText then
                mobName = cleanMobQuestName(descText)
            end
            local curProg, maxProg = 0, 0
            local progLabel = tqf.Frame:FindFirstChild("progress")
            if progLabel and progLabel.Text ~= "" then
                local c, m = progLabel.Text:match("(%d+)%s*/%s*(%d+)")
                if c and m then
                    curProg = tonumber(c) or 0
                    maxProg = tonumber(m) or 0
                end
            end
            if mobName and mobName ~= "" then
                local isSeaMismatch = false
                if SeaIndex == 2 and (mobName:find("Venomous") or mobName:find("Hydra") or mobName:find("Turtle") or mobName:find("Haunted") or mobName:find("Peanut") or mobName:find("Bandit") or mobName:find("Dragon Crew")) then
                    isSeaMismatch = true
                elseif SeaIndex == 3 and (mobName:find("Raider") or mobName:find("Mercenary") or mobName:find("Swan") or mobName:find("Factory") or mobName:find("Water Fighter") or mobName:find("Sea Soldier")) then
                    isSeaMismatch = true
                end
                if not isSeaMismatch then
                    return mobName, fullTitle, curProg, maxProg
                else
                    pcall(function()
                        tqf.Enabled = false
                    end)
                end
            end
        end
        
        -- HUDRoot QuestWindow (Update 30+ React UI)
        local hudRoot = pg:FindFirstChild("HUDRoot")
        local questWin = hudRoot and hudRoot:FindFirstChild("Root") and hudRoot.Root:FindFirstChild("HUD")
            and hudRoot.Root.HUD:FindFirstChild("CoreSafeArea") and hudRoot.Root.HUD.CoreSafeArea:FindFirstChild("QuestWindow")
        if questWin and questWin.Visible then
            local titleObj = questWin:FindFirstChild("Title_1")
            local fullTitle = titleObj and titleObj.Text or ""
            if isQuestTitleLine(fullTitle) then
                local mob = cleanMobQuestName(fullTitle) or ""
                local c, m = fullTitle:match("%((%d+)%s*/%s*(%d+)%)")
                if not c then c, m = fullTitle:match("(%d+)%s*/%s*(%d+)") end
                if mob ~= "" then
                    return mob, fullTitle, tonumber(c) or 0, tonumber(m) or 0
                end
            end
        end

        -- Legacy Main.Quest
        local legacy = pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Quest")
        if legacy and legacy.Visible then
            local titleObj = legacy:FindFirstChild("Container") and legacy.Container:FindFirstChild("QuestTitle") and legacy.Container.QuestTitle:FindFirstChild("Title")
            local fullTitle = titleObj and titleObj.Text or ""
            local mob, curProg, maxProg = "", 0, 0
            if isQuestTitleLine(fullTitle) then
                mob = cleanMobQuestName(fullTitle) or ""
                local c, m = fullTitle:match("%((%d+)%s*/%s*(%d+)%)")
                if c and m then
                    curProg = tonumber(c) or 0
                    maxProg = tonumber(m) or 0
                end
            end
            if mob and mob ~= "" then
                return mob, fullTitle, curProg, maxProg
            end
        end

        -- Fallback vet can: quet sau cay UI tim label "Defeat..." (game doi ten/restructure UI
        -- la 2 duong tren hut). Throttle 2s + cache de khoi lag vong farm.
        getgenv().KaitunQuestDeep = getgenv().KaitunQuestDeep or { at = 0, mob = nil, title = "", cur = 0, max = 0 }
        local deep = getgenv().KaitunQuestDeep
        if tick() - (tonumber(deep.at) or 0) >= 2 then
            deep.at = tick()
            deep.mob, deep.title, deep.cur, deep.max = nil, "", 0, 0
            pcall(function()
                local function isGuiVisible(obj)
                    local cur = obj
                    while cur and cur:IsA("GuiObject") do
                        if not cur.Visible then return false end
                        cur = cur.Parent
                    end
                    return true
                end
                local function scan(inst)
                    if deep.mob then return end
                    if (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) and isGuiVisible(inst) then
                        local t = inst.Text
                        -- Bat buoc dang "Defeat <so> ..." / "Đánh bại <so> ..." (loai "Defeated ..." gay nhan oan -> abandon oan)
                        if isQuestTitleLine(t) then
                            local mob = cleanMobQuestName(t)
                            local isDummyBandit = (SeaIndex and SeaIndex > 1) and (mob and (mob:upper() == "BANDITS" or mob:upper() == "BANDIT"))
                            if mob and mob ~= "" and not isDummyBandit then
                                local c, m = t:match("%((%d+)%s*/%s*(%d+)%)")
                                if not c then c, m = t:match("(%d+)%s*/%s*(%d+)") end
                                deep.mob, deep.title = mob, t
                                deep.cur, deep.max = tonumber(c) or 0, tonumber(m) or 0
                                return
                            end
                        end
                    end
                    for _, ch in ipairs(inst:GetChildren()) do
                        if deep.mob then return end
                        scan(ch)
                    end
                end
                scan(pg)
            end)
        end
        if deep.mob and deep.mob ~= "" then
            return deep.mob, deep.title, deep.cur, deep.max
        end
        return nil, nil, 0, 0
    end
    _G.ParseCurrentQuest = ParseCurrentQuest
    getgenv().ParseCurrentQuest = ParseCurrentQuest
    function J.GetCurrentClaimQuest(W)
        return ParseCurrentQuest()
    end
    function J.StartQuest(W, a)
        pcall(function()
            if CombatController then
                CombatController._fixedAnchorPos = nil
                CombatController._lastMobTarget = nil
                CombatController._lastTweenTarget = nil
                CombatController._lastTweenTime = 0
            end
            getgenv().KaitunMismatchCount = nil
        end)
        return Remotes.CommF_:InvokeServer("StartQuest", W, a)
    end
    -- Nhan quest bypass (KHONG tween ra NPC) + chong spam reset progress:
    -- StartQuest goi lai se reset quest ve 0/8, nen cung quest khong goi lai trong 8s.
    -- Goi BAT DONG BO: remote treo cung khong dung luong farm.
    getgenv().KaitunLastTakeQuest = getgenv().KaitunLastTakeQuest or { id = "", at = 0 }
    local function KaitunTakeQuest(questId, questIdx)
        local now = os.clock()
        local last = getgenv().KaitunLastTakeQuest
        local key = tostring(questId) .. ":" .. tostring(questIdx)
        if last.inFlight then return false end
        if now < (tonumber(last.coolUntil) or 0) then return false end
        if last.id == key and now - (tonumber(last.at) or 0) < 8 then
            return false
        end
        last.id = key
        last.at = now
        last.inFlight = true
        local character = LocalPlayer.Character
        local job = tostring(game.JobId)
        task.spawn(function()
            pcall(function()
                if _G.Stop or _G.ActiveMeleeQuest or LocalPlayer.Character ~= character
                    or tostring(game.JobId) ~= job then return end
                J.StartQuest(questId, questIdx)
            end)
            last.inFlight = false
        end)
        return true
    end
    -- Abandon an toan, chong vong nhan-huy spam:
    -- + Quest co progress>0 bao gio cung duoc giu (huy mat tien do).
    -- + Mismatch phai lap lai 3 lan lien tiep (UI hut 1-2 nhip khong giet oan quest).
    -- + Sau abandon nghi 10s cho server/UI on dinh.
    -- Tra ve true neu vua abandon.
    local function KaitunSafeAbandon(questKey, curProg)
        getgenv().KaitunAbandonGuard = getgenv().KaitunAbandonGuard or {}
        local g = getgenv().KaitunAbandonGuard
        curProg = tonumber(curProg) or 0
        if curProg > 0 then g[questKey] = nil return false end
        g[questKey] = (tonumber(g[questKey]) or 0) + 1
        if g[questKey] >= 3 then
            g[questKey] = nil
            getgenv().KaitunLastTakeQuest = getgenv().KaitunLastTakeQuest or { id = "", at = 0 }
            getgenv().KaitunLastTakeQuest.coolUntil = os.clock() + 10
            return true
        end
        return false
    end
    ScriptStorage.MobRegions = {}
    for W, W in game:GetService("ReplicatedStorage").FortBuilderReplicatedSpawnPositionsFolder:GetChildren() do
        ScriptStorage.MobRegions[tostring(W)] = ScriptStorage.MobRegions[tostring(W)] or {}
        table.insert(ScriptStorage.MobRegions[tostring(W)], W.CFrame)
    end
    
    TweenController = {}
    getgenv().TweenController = TweenController
    local LastCheckTime = 0
    local LastDistance = math.huge
    local W = 0
    local W = {}
    for a, a in game.ReplicatedStorage.NPCs:GetChildren() do if a.Name == 'Set Home Point' then table.insert(W, a:GetModelCFrame()) end end
    function TweenController.Update()
        local a = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if a then
            HumanoidRootPart = a
        end
    end
    function GetPortal(a)
        local h, X = 9e9, nil
        for w, w in Portals do
            local D = CaculateDistance(w, a)
            if D < (CaculateDistance(a) - 300) and D < h then
                h = D
                X = w
            end
        end
        if X then
            Remotes.CommF_:InvokeServer("requestEntrance", X)
            return task.wait()
        end
    end
    function GetEntries(a)
        local h, X = 9e9, nil
        for w, w in W do
            local W = CaculateDistance(w, a)
            if W < (CaculateDistance(a) - 700) and W < h then
                h = W
                X = w
            end
        end
        if X then if os.time() - 0 > 30 then for W = 1, 10, 1 do task.wait() end end end
    end
function CheckLegendaryItems()
    return CheckItem("God's Chalice") or CheckItem("Fist of Darkness") or CheckItem("Sweet Chalice") or CheckItem("Hallow Essence") or CheckItem("Flower1") or CheckItem("Special Microchip")
end
function HasFruitOnHand()
    local LP = game.Players.LocalPlayer
    for _, container in ipairs({LP:FindFirstChild("Backpack"), LP.Character}) do
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and (string.find(tool.Name, "Fruit") or tool:FindFirstChild("EatRemote", true)) then
                    return true
                end
            end
        end
    end
    return false
end
 function InArea(pos)
        local WorldOrigin = workspace:FindFirstChild("_WorldOrigin")
        if not WorldOrigin or not WorldOrigin:FindFirstChild("Locations") then return nil end
        local posVec = typeof(pos) == "CFrame" and pos.Position or pos
        local best, bestScale = nil, 0
        for _, v in next, WorldOrigin.Locations:GetChildren() do
            if v:FindFirstChild("Mesh") and (posVec - v.Position).Magnitude <= (v.Mesh.Scale.X / 2) + 500 then
                if v.Mesh.Scale.X > bestScale then
                    bestScale = v.Mesh.Scale.X
                    best = v
                end
            end
        end
        return best
    end
    function GetSpawnPoint(pos)
        local spawns = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("PlayerSpawns") and workspace._WorldOrigin.PlayerSpawns:FindFirstChild(game.Players.LocalPlayer.Team.Name)
        if not spawns then return nil end   
        local posVec = typeof(pos) == "CFrame" and pos.Position or typeof(pos) == "Vector3" and pos or pos.Position
        for _, v in next, spawns:GetChildren() do
            if v:FindFirstChild("Part") and (v.Part.Position - posVec).Magnitude <= 2500 then
                return v
            end
        end
        return nil
    end
    local NoBypassEntrances = {
        Vector3.new(923.21252441406, 126.9760055542, 32852.83203125),
    }
    function IsNoBypassEntrance(targetPos)
        local bestDist, bestPortal = math.huge, nil
        for _, portal in next, Portals do
            local d = (portal - targetPos).Magnitude
            if d < bestDist then
                bestDist = d
                bestPortal = portal
            end
        end
        if not bestPortal then return false end
        for _, pos in ipairs(NoBypassEntrances) do
            if (bestPortal - pos).Magnitude < 5 or (targetPos - pos).Magnitude < 5 then return true end
        end
        return false
    end
    function CanBypassTeleport(targetPos)
        -- Mục tiêu Đảo Trời Sea 1 chỉ dùng requestEntrance, không reset bypass.
        if SeaIndex == 1 and targetPos and targetPos.Y >= 250 and targetPos.X <= -3500 then
            return false
        end
        if IsNoBypassEntrance(targetPos) then return false end
        local area = InArea(targetPos)
        if not area then return false end
        local areaName = area.Name
        if areaName:find("Dimension") or areaName:find("Submerged") or areaName == "Sealed Cavern" or areaName:lower():find("under") then return false end
        if CheckLegendaryItems() then return false end
        if HasFruitOnHand() then return false end
        local data = game.Players.LocalPlayer:FindFirstChild("Data")
        local lso = data and data:FindFirstChild("LastSpawnPoint")
        if lso and lso.Value == "SubmergedIsland" then return false end
        local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        if (targetPos - hrp.Position).Magnitude <= 3500 then return false end
        return true
    end
    function GetBypassCFrame(targetPos)
        local bestVal, bestSpawn = math.huge, nil
        local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        local spawns = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("PlayerSpawns") and workspace._WorldOrigin.PlayerSpawns:FindFirstChild(game.Players.LocalPlayer.Team.Name)
        if not spawns then return nil end
        local currentSpawn = GetSpawnPoint(hrp)
        for _, v in next, spawns:GetChildren() do
            if v:FindFirstChild("Part") then
                local toTarget = (targetPos - hrp.Position).Magnitude
                local spawnToPlayer = (v.Part.Position - hrp.Position).Magnitude
                local spawnToTarget = (v.Part.Position - targetPos).Magnitude
                local spawnPoint = GetSpawnPoint(v.Part)
                if toTarget >= 3000 and spawnPoint ~= currentSpawn and spawnToPlayer <= 10000 and spawnToTarget <= bestVal then
                    bestVal = spawnToTarget
                    bestSpawn = v
                end
            end
        end
        return bestSpawn
    end
    function BypassTP(targetPos)
    if true then return false end
        if not CanBypassTeleport(targetPos) then return false end
        local targetSpawn = GetBypassCFrame(targetPos)
        if not targetSpawn then return false end
        local char = game.Players.LocalPlayer.Character
        if not char then return false end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return false end
        pcall(function() char.LastSpawnPoint.Disabled = true end)
        Remotes.CommF_:InvokeServer("SetLastSpawnPoint", targetSpawn.Name)
        Remotes.CommF_:InvokeServer("SetSpawnPoint")
        char:PivotTo(targetSpawn.Part.CFrame)
        hum:ChangeState(15)
        repeat task.wait() until game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").Health > 0
        return true
    end
    local _lastRequestEntranceTime = 0
    local _lastRequestEntranceTarget = nil
    function RequestEntrance(pos)
        local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end

        local targetPos = typeof(pos) == "CFrame" and pos.Position or (typeof(pos) == "Vector3" and pos or Vector3.zero)
        local playerPos = hrp.Position
        local currentDist = (playerPos - targetPos).Magnitude

        -- Nếu khoảng cách hiện tại < 1500 studs thì tween trực tiếp, không gọi portal
        if currentDist < 1500 then return false end

        local bestDist, bestPortal = math.huge, nil
        for _, portal in next, Portals do
            local d = (portal - targetPos).Magnitude
            if d < bestDist then
                bestDist = d
                bestPortal = portal
            end
        end

        if not bestPortal then return false end

        -- Chỉ dùng portal nếu:
        -- 1. Người chơi đang ở xa portal đó (> 1500 studs)
        -- 2. Và portal giúp người chơi rút ngắn khoảng cách ít nhất 1500 studs (tránh loop khi đã ở cùng đảo/tầng mây)
        local distFromPlayerToPortal = (playerPos - bestPortal).Magnitude
        if distFromPlayerToPortal > 1500 and (bestDist + 1500) < currentDist then
            if _lastRequestEntranceTarget == bestPortal and (os.clock() - _lastRequestEntranceTime) < 6 then
                return false
            end
            _lastRequestEntranceTime = os.clock()
            _lastRequestEntranceTarget = bestPortal

            if TweenInstance then pcall(function() TweenInstance:Cancel() end) end
            pcall(function()
                Remotes.CommF_:InvokeServer("requestEntrance", bestPortal)
            end)
            task.wait(1)

            local newHrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if newHrp and (newHrp.Position - targetPos).Magnitude < (currentDist - 800) then
                return true
            end
            return false
        end
        return false
    end
    local _BossLookup = nil
    local function IsBossTargetName(mName)
        if not mName or mName == "" then return false end
        if not _BossLookup then
            _BossLookup = {
                ["rip_indra"] = true, ["rip_indra True Form"] = true, ["Dough King"] = true, ["Cake Prince"] = true,
                ["Darkbeard"] = true, ["Soul Reaper"] = true, ["Don Swan"] = true, ["Saber Expert"] = true,
                ["Cursed Captain"] = true, ["Mob Leader"] = true, ["Deandre"] = true, ["Urban"] = true,
                ["Diablo"] = true, ["Tyrant of the Skies"] = true, ["Longma"] = true, ["Core"] = true,
                ["Bobby"] = true, ["The Gorilla King"] = true, ["Vice Admiral"] = true, ["Ice Admiral"] = true,
                ["Swan"] = true, ["Chief Warden"] = true, ["Warden"] = true, ["Magma Admiral"] = true,
                ["Fishman Lord"] = true, ["Wysper"] = true, ["Thunder God"] = true, ["Cyborg"] = true,
                ["Diamond"] = true, ["Jeremy"] = true, ["Fajita"] = true, ["Smoke Admiral"] = true,
                ["Awakened Ice Admiral"] = true, ["Tide Keeper"] = true, ["Stone"] = true, ["Island Empress"] = true,
                ["Kilo Admiral"] = false, ["Captain Elephant"] = false, ["Beautiful Pirate"] = false,
                ["Cake Queen"] = true, ["Hydra Leader"] = false, ["Orbitus"] = true
            }
            pcall(function()
                local quests = require(game:GetService("ReplicatedStorage"):WaitForChild("Quests"))
                for _, qData in pairs(quests) do
                    for _, subData in pairs(qData) do
                        if subData.Task then
                            for mobName, count in pairs(subData.Task) do
                                if count == 1 then
                                    _BossLookup[tostring(mobName)] = true
                                end
                            end
                        end
                    end
                end
            end)
        end
        return _BossLookup[tostring(mName)] == true
    end

    local CurrentTweenTarget = nil
    local LastTweenCreate = 0
    -- Character travel uses one native linear TweenService tween, independent of Heartbeat FPS.
    -- [CỔNG CURSED SHIP] Vào/ra bằng điểm teleport, không bay xuyên ~33k studs
    local CURSED_GATE = Vector3.new(-6496.89795, 89.0350037, -116.509003)
    local CURSED_EXIT = Vector3.new(924.639771, 125.397652, 32844.3906)
    local CURSED_INSIDE_R = 5000
    local CURSED_CROSS_D = 8000
TweenInstance = nil
TweenDebounce = false

-- Portals: Học từ Dump - portal routing đúng theo SeaIndex
Portals = ({
    {   -- Sea 1
        ["Sky Area 1"] = CFrame.new(-4166.6, 5469.7, 380.2),
        ["Sky Area 2"] = CFrame.new(-6023.6, 5469.7, 0),
        ["Fish Man"]   = CFrame.new(61163.9, 11.68, 1819.8),
        ["Whirl Pool"] = CFrame.new(3864.7, 6.74, -1926.2),
    },
    {   -- Sea 2
        ["Mansion"]             = CFrame.new(-288.5, 306.1, 598.0),
        ["Swan's room"]         = CFrame.new(2284.9, 15.15, 905.5),
        ["Ghost Ship Entrance"] = CFrame.new(-6508.6, 89.0, -132.8),
        ["Ghost Ship"]          = CFrame.new(923.2, 127.0, 32852.8),
    },
    {}  -- Sea 3
})[SeaIndex] or {}

-- Build portal routes list (học từ Dump fn48)
local function BuildPortalRoutes()
    local routes = {}
    if SeaIndex == 1 then
        local map = Services.Workspace:FindFirstChild("Map")
        local ts = map and map:FindFirstChild("TeleportSpawn")
        local entrance = ts and ts:FindFirstChild("Entrance")
        entrance = entrance and entrance.CFrame or CFrame.new(4050.3, -1.7, -1814.1)
        local exit = ts and ts:FindFirstChild("Exit")
        exit = exit and exit.CFrame or CFrame.new(61170, -2, 1952.8)
        if Portals["Fish Man"] then table.insert(routes, {From = entrance, To = Portals["Fish Man"], Name = "Fish Man"}) end
        if Portals["Whirl Pool"] then table.insert(routes, {From = exit, To = Portals["Whirl Pool"], Name = "Whirl Pool"}) end
    elseif SeaIndex == 2 then
        if Portals["Ghost Ship Entrance"] and Portals["Ghost Ship"] then
            table.insert(routes, {From = Portals["Ghost Ship Entrance"], To = Portals["Ghost Ship"], Name = "Ghost Ship"})
            table.insert(routes, {From = Portals["Ghost Ship"], To = Portals["Ghost Ship Entrance"], Name = "Ghost Ship Entrance"})
        end
    end
    return routes
end

-- Kiểm tra có cần đi portal không (học từ Dump fn49)
local function FindBestPortal(destination)
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local destPos = typeof(destination) == "CFrame" and destination.Position or destination
    local myPos = hrp.Position
    local dist = (myPos - destPos).Magnitude
    if dist < 1000 then return nil end

    -- Swan's room special case (Sea 2)
    if SeaIndex == 2 and Portals.Mansion and Portals["Swan's room"] then
        local swanPos = Portals["Swan's room"].Position
        local inSwanDest = (destPos - swanPos).Magnitude <= 300
        local inSwanMe = (myPos - swanPos).Magnitude <= 300
        if inSwanDest ~= inSwanMe then
            if inSwanDest then return {From = Portals.Mansion, To = Portals["Swan's room"], Name = "Swan's room"} end
            return {From = Portals["Swan's room"], To = Portals.Mansion, Name = "Mansion"}
        end
    end

    local routes = BuildPortalRoutes()
    local bestSaving, bestRoute = 0, nil
    for _, route in ipairs(routes) do
        local toDistFromMe = (myPos - route.From.Position).Magnitude
        local toDistFromDest = (route.To.Position - destPos).Magnitude
        local saving = dist - toDistFromMe + toDistFromDest
        -- Chỉ dùng portal nếu tiết kiệm được > 500 studs và đến gần hơn
        if saving > 500 and saving > bestSaving and toDistFromDest < dist then
            bestSaving = saving
            bestRoute = route
        end
    end
    return bestRoute
end

do
    local lastX, lastY, lastZ = 0, 0, 0

        local CURSED_GATE = Vector3.new(-6496.89795, 89.0350037, -116.509003)
    local CURSED_EXIT = Vector3.new(924.639771, 125.397652, 32844.3906)
    local CURSED_INSIDE_R = 5000
    local CURSED_CROSS_D = 8000
  function TweenController.Create(target)
        if not target or TweenDebounce or _G.Stop or getgenv().YamiPaused then return false end
        -- Chuẩn hóa target rõ ràng, không truy cập .X/.Y/.Z trên giá trị nil.
        local targetType = typeof(target)
        local targetCFrame, targetPos
        if targetType == "CFrame" then
            targetCFrame = target
            targetPos = target.Position
        elseif targetType == "Vector3" then
            targetPos = target
            targetCFrame = CFrame.new(target)
        elseif targetType == "Instance" and target:IsA("BasePart") then
            targetPos = target.Position
            targetCFrame = target.CFrame
        elseif targetType == "Instance" and target:IsA("Model") then
            targetCFrame = target:GetPivot()
            targetPos = targetCFrame.Position
        else
            return false
        end
        if typeof(targetPos) ~= "Vector3" or typeof(targetCFrame) ~= "CFrame" then return false end

        local character = game.Players.LocalPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        if (hrp.Position - targetPos).Magnitude < 6 then return end
        if TweenInstance and TweenInstance.PlaybackState == Enum.PlaybackState.Playing and CurrentTweenTarget then
            if (targetPos - CurrentTweenTarget).Magnitude < 15 then return end
        end
        if SeaIndex == 1 then
            local FISHMAN_ENTRANCE = Vector3.new(4050.31104, -1.68800354, -1814.12402)
            
            -- Vào Đảo Người Cá
            if hrp.Position.X < 50000 and targetPos.X > 50000 then
                local distToWhirlpool = (hrp.Position - FISHMAN_ENTRANCE).Magnitude
                if distToWhirlpool > 20 then
                    local bypassThresh = (Config and Config.Setup and Config.Setup.BypassTPThreshold) or 185
                    return TweenController.Create(CFrame.new(FISHMAN_ENTRANCE))
                else
                    if TweenInstance then pcall(function() TweenInstance:Cancel() end) end
                    hrp.Velocity = Vector3.zero
                    hrp.CFrame = CFrame.new(FISHMAN_ENTRANCE)
                    task.wait(0.1)
                    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if hum then hum.Jump = true end
                    task.wait(0.5)
                    CurrentTweenTarget = nil
                    return true
                end
            end
            
            -- Ra Đảo Người Cá
            if hrp.Position.X > 50000 and targetPos.X < 50000 then
                if TweenInstance then pcall(function() TweenInstance:Cancel() end) end
                local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.Health = 0 end
                task.wait(1)
                CurrentTweenTarget = nil
                return true
            end
        end
        local dist = CaculateDistance(targetCFrame)
        if not game.Players.LocalPlayer.Character:FindFirstChild('highlight') then
                    local Test = Instance.new('Highlight')
                    Test.Name = "highlight"
                    Test.Enabled = true
                    Test.FillColor = Color3.fromRGB(255, 165, 0)
                    Test.OutlineColor = Color3.fromRGB(255, 255, 255)
                    Test.FillTransparency = 0.5
                    Test.OutlineTransparency = 0.2
                    Test.Parent = game.Players.LocalPlayer.Character
                end
        for _, part in ipairs(game.Players.LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
        local head = game.Players.LocalPlayer.Character:FindFirstChild("Head")
        if head and head:FindFirstChild("bac ky") then
            pcall(function() head["bac ky"]:Destroy() end)
        end
        -- [CỔNG CURSED SHIP] Ngoài<->trong tàu đi qua điểm teleport.
        -- Chỉ điều hướng khi 2 đầu cách nhau xa (xuyên biên giới ~33k); ở gần nhau thì
        -- chắc chắn cùng phía, tween thẳng (tránh mob trong tàu nhưng xa điểm exit bị tưởng ở ngoài).
        do
            local crossDist = (hrp.Position - targetPos).Magnitude
            local inShipMe = (hrp.Position - CURSED_EXIT).Magnitude < CURSED_INSIDE_R
            local inShipTarget = (targetPos - CURSED_EXIT).Magnitude < CURSED_INSIDE_R
            if crossDist > CURSED_CROSS_D and inShipMe ~= inShipTarget then
                if inShipMe then
                    local interior = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("GhostShipInterior")
                    local door = interior and interior:FindFirstChild("Teleport")
                    if not door then return true end
                    local doorway = door.Position - door.CFrame.LookVector * 10 - Vector3.new(0, door.Size.Y * 0.4, 0)
                    if (hrp.Position - doorway).Magnitude > 12 then
                        return TweenController.Create(CFrame.new(doorway))
                    end
                    TweenController.StopMovement(true)
                    local now = os.clock()
                    if not TweenController._cursedExitHopAt or now >= TweenController._cursedExitHopAt then
                        TweenController._cursedExitHopAt = now + 20
                        SetTask("SubTask", "Ghost Ship exit unavailable | hopping server")
                        task.spawn(function() pcall(function() Hop.A(12) end) end)
                    end
                    return true
                end
                local pad = CURSED_GATE
                if (hrp.Position - pad).Magnitude > 40 then
                    TweenController._cursedWait = nil
                    return TweenController.Create(CFrame.new(pad))
                end
                -- Cổng Ghost Ship cần requestEntrance; đứng đúng tâm Part không tự chuyển cảnh.
                local now = os.clock()
                if not TweenController._cursedWait or now - TweenController._cursedWait >= 3 then
                    TweenController._cursedWait = now
                    local destination = (not inShipMe) and CURSED_EXIT or CURSED_GATE
                    pcall(function()
                        Remotes.CommF_:InvokeServer("requestEntrance", destination)
                    end)
                end
                return true
            else
                TweenController._cursedWait = nil
            end
        end
        -- [CỔNG MIRROR DIMENSION / CAKE PRINCE] Ngoài<->trong phòng gương
        if SeaIndex == 3 then
            local KATA_GATE = Vector3.new(-2151.82, 149.32, -12404.9)
            local KATA_ROOM = Vector3.new(-2089.865, 4536.924, -14800.007)
            local targetInMirror = (targetPos.Y > 3500 or targetPos.Y < -100) and (targetPos - KATA_ROOM).Magnitude < 2000
            local meInMirror = (hrp.Position.Y > 3500 or hrp.Position.Y < -100) and (hrp.Position - KATA_ROOM).Magnitude < 2000
            if targetInMirror and not meInMirror then
                local distToGate = (hrp.Position - KATA_GATE).Magnitude
                if distToGate > 15 then
                    return TweenController.Create(CFrame.new(KATA_GATE))
                else
                    pcall(function()
                        local bm = workspace.Map:FindFirstChild("CakeLoaf")
                        bm = bm and bm:FindFirstChild("BigMirror")
                        local mainPart = bm and bm:FindFirstChild("Main")
                        if mainPart and firetouchinterest then
                            firetouchinterest(hrp, mainPart, 0)
                            task.wait(0.1)
                            firetouchinterest(hrp, mainPart, 1)
                        end
                    end)
                end
            end
        end
        if CaculateDistance(Vector3.new(11256, -2138.0, 9888), targetCFrame) < (CaculateDistance(targetCFrame) - 700) and SeaIndex == 3 then
            if ScriptStorage.Backpack["Feathered Visage"] then
            local submarineDock = CFrame.new(-16269.0, 23, 1371)
            if CaculateDistance(submarineDock) > 60 then return TweenController.Create(submarineDock) and task.wait(1) end
            local netModule = require(game.ReplicatedStorage.Modules.Net)
            netModule:RemoteFunction('SubmarineWorkerSpeak'):InvokeServer('TravelToSubmergedIsland')
            AwaitUntilPlayerLoaded(game.Players.LocalPlayer)
            end
        end
        local hum = character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 or hrp.Anchored then return false end
        local settings = getgenv().KaitunMovementConfig
        local speed = math.clamp(tonumber(type(settings) == "table" and settings.Speed) or 275, 50, 325)
        local bv = hrp:FindFirstChild("GodmaxFloat")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "GodmaxFloat"
            bv.Parent = hrp
        end
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.P = 10000
        if hum.FloorMaterial ~= Enum.Material.Air then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        hum.PlatformStand = false
        if TweenInstance then pcall(function() TweenInstance:Cancel() end) end
        CurrentTweenTarget = targetPos
        LastTweenCreate = os.clock()
        local mover = {PlaybackState = Enum.PlaybackState.Playing}
        local connection
        local started, nextRaise = os.clock(), 0
        local cap = speed
        local expected = hrp.Position
        local function finish(state)
            if connection then connection:Disconnect(); connection = nil end
            mover.PlaybackState = state
            if TweenInstance == mover then
                TweenInstance = nil
                CurrentTweenTarget = nil
                if getgenv().Tween == mover then getgenv().Tween = nil end
                if state == Enum.PlaybackState.Completed and game.Players.LocalPlayer.Character == character then
                    TweenController.HoldPosition()
                end
            end
        end
        function mover:Cancel() finish(Enum.PlaybackState.Cancelled) end
        TweenInstance = mover
        getgenv().Tween = mover
        connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
            if TweenInstance ~= mover or _G.Stop or game.Players.LocalPlayer.Character ~= character
                or not hrp.Parent or hum.Health <= 0 or hrp.Anchored or os.clock() - started > 120 then
                finish(Enum.PlaybackState.Cancelled)
                return
            end
            local current = hrp.Position
            local remaining = targetPos - current
            local distance = remaining.Magnitude
            if distance <= 2.5 then
                hrp.CFrame = targetCFrame
                finish(Enum.PlaybackState.Completed)
                return
            end
            -- Follow actual replicated position after corrections instead of dragging an old trajectory.
            if (current - expected).Magnitude > 40 then
                cap = math.max(120, cap * 0.7)
                nextRaise = os.clock() + 3
            elseif os.clock() >= nextRaise then
                cap = math.min(speed, cap * 1.08)
                nextRaise = os.clock() + 1.5
            end
            local step = math.min(cap * math.min(dt, 0.1), 18, distance)
            expected = current + remaining.Unit * step
            hrp.CFrame = CFrame.new(expected) * targetCFrame.Rotation
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        return mover
    end

    TweenController.HoldPosition = function(targetCF)
        pcall(function()
            if TweenInstance then TweenInstance:Cancel() end
        end)
        TweenInstance = nil
        getgenv().Tween = nil
        CurrentTweenTarget = nil
        LastTweenCreate = 0
        local char = game.Players.LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and not hum.PlatformStand then
            hum.PlatformStand = true
        end
        if hrp then
            if targetCF then
                local tPos = (typeof(targetCF) == "CFrame" and targetCF.Position) or (typeof(targetCF) == "Vector3" and targetCF)
                if tPos and (hrp.Position - tPos).Magnitude > 3 then
                    if typeof(targetCF) == "CFrame" then
                        hrp.CFrame = targetCF
                    elseif typeof(targetCF) == "Vector3" then
                        hrp.CFrame = CFrame.new(targetCF)
                    end
                end
            end
            if hrp.AssemblyLinearVelocity.Magnitude > 0.05 then
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
            if hrp.AssemblyAngularVelocity.Magnitude > 0.05 then
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            local bv = hrp:FindFirstChild("GodmaxFloat")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.Name = "GodmaxFloat"
                bv.Parent = hrp
            end
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bv.Velocity = Vector3.zero
        end
    end

    TweenController.StopMovement = function(destroyFloat)
        pcall(function()
            if TweenInstance then TweenInstance:Cancel() end
        end)
        TweenInstance = nil
        getgenv().Tween = nil
        CurrentTweenTarget = nil
        LastTweenCreate = 0
        local char = game.Players.LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if destroyFloat then
            if hum then
                hum.PlatformStand = false
            end
            if hrp then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                local bv = hrp:FindFirstChild("GodmaxFloat")
                if bv then pcall(function() bv:Destroy() end) end
            end
        else
            -- Giữ nhân vật lơ lửng tại chỗ, TUYỆT ĐỐI KHÔNG để rơi xuống!
            if hum then
                hum.PlatformStand = true
            end
            if hrp then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                local bv = hrp:FindFirstChild("GodmaxFloat")
                if not bv then
                    bv = Instance.new("BodyVelocity")
                    bv.Name = "GodmaxFloat"
                    bv.Parent = hrp
                end
                bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                bv.Velocity = Vector3.zero
            end
        end
    end

    TweenController.Update = function()
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        HumanoidRootPart = hrp
    end
end

    local W = {}
    local a = game:GetService('Players')
    local h = game:GetService("RunService")
    local h = game:GetService('ReplicatedStorage')
    local X = game:GetService("Workspace")
    local X = game:GetService("VirtualInputManager")
    local X = a.LocalPlayer
    local X = h:WaitForChild('Modules')
    local w = X:WaitForChild("Net")
    local X = w:WaitForChild("RE/RegisterAttack")
    local X = w:WaitForChild('RE/RegisterHit')
    local X = w:WaitForChild('RE/ShootGunEvent')
    local X = h:WaitForChild("Remotes"):WaitForChild('Validator2')
    local h = game.ReplicatedStorage.Modules
    local X = h.Net
    local h, h = X:WaitForChild("RE/RegisterHit"), X:WaitForChild('RE/RegisterAttack')
    local h = {}

    local function IsRaidKillAuraIsland()
        local inRaid = (getgenv().IsInRaid and getgenv().IsInRaid()) or (IsInRaid and IsInRaid())
        if not inRaid then return false end
        local rMax = (CombatController and CombatController.RaidMaxIsland) or 0
        local curIsl = (CombatController and CombatController.RaidIsland) or (FunctionsHandler and FunctionsHandler.RaidController and FunctionsHandler.RaidController.Methods and FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland and FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call())
        local curIdx = (curIsl and tonumber(string.match(tostring(curIsl.Name), "Island (%d+)"))) or rMax
        return curIdx >= 4
    end
    getgenv().IsRaidKillAuraIsland = IsRaidKillAuraIsland

    getgenv().KaitunRaidAuraPulse = function()
        local env = getgenv()
        local status = env.KaitunRaidAuraStatus
        if not status then
            status = {Attempts = 0, Matched = 0, NextAt = 0}
            env.KaitunRaidAuraStatus = status
        end
        local now = os.clock()
        if now < status.NextAt then return end
        status.NextAt = now + 0.25
        status.Matched = 0
        status.Active = false
        if not IsRaidKillAuraIsland() then status.Reason = "not island 4/5"; return end
        local center = CombatController and CombatController.RaidCenter
        local char = game.Players.LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not center or not root or (root.Position - center.Position).Magnitude > 1000 then
            status.Reason = "travelling to island"; return
        end
        local enemies = workspace:FindFirstChild("Enemies")
        if not enemies then status.Reason = "enemies unavailable"; return end
        status.Active = true
        status.Reason = "running"
        status.Island = CombatController.RaidMaxIsland
        for _, mob in ipairs(enemies:GetChildren()) do
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local part = mob:FindFirstChild("HumanoidRootPart")
            if hum and part and hum.Health > 0 and (part.Position - center.Position).Magnitude <= 800 then
                status.Matched += 1
                status.Attempts += 1
                local ok, err = pcall(function() hum.Health = 0 end)
                if not ok then status.Error = tostring(err) end
            end
        end
    end

    function GetAllBladeHits()
        bladehits = {}
        local char = game.Players.LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return bladehits end
        local isKA = IsRaidKillAuraIsland and IsRaidKillAuraIsland()
        local maxRange = 60
        for X, X in pairs(workspace.Enemies:GetChildren()) do
            if X:FindFirstChildOfClass('Humanoid') and X:FindFirstChild('HumanoidRootPart') and X.Humanoid.Health > 0 and (X.HumanoidRootPart.Position - hrp.Position).Magnitude <= maxRange then
                table.insert(bladehits, X)
            end
        end
        return bladehits
    end
    function Getplayerhit()
        bladehits = {}
        local char = game.Players.LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return bladehits end
        for X, X in pairs(workspace.Characters:GetChildren()) do
            if X.Name ~= game.Players.LocalPlayer.Name and X:FindFirstChildOfClass('Humanoid') and X:FindFirstChild('HumanoidRootPart') and X.Humanoid.Health > 0 and (X.HumanoidRootPart.Position - hrp.Position).Magnitude <= 60 then
                table.insert(bladehits, X)
            end
        end
        return bladehits
    end
    local X = (Services.ReplicatedStorage.Modules.Net)
    local w = X:WaitForChild("RE/RegisterAttack", 15)
    local D = X:WaitForChild("RE/RegisterHit", 15)
    assert(w and w:IsA("RemoteEvent") and D and D:IsA("RemoteEvent"), "KaitunBF: combat remotes unavailable")
    function h:Attack()
        local X = {}
        for _, y in pairs(GetAllBladeHits()) do table.insert(X, y) end
        for _, y in pairs(Getplayerhit()) do table.insert(X, y) end
        if #X == 0 then return end
        
        -- Cấu trúc hit hợp lệ chuẩn Blox Fruits (không gửi token giả 078da5141 gây kick Error 267)
        local hitsList = {}
        local primaryPart = nil
        for _, L in pairs(X) do
            local eHrp = L:FindFirstChild("HumanoidRootPart")
            local eHead = L:FindFirstChild("Head") or L.PrimaryPart or eHrp
            if not primaryPart then primaryPart = eHead end
            if eHrp then
                table.insert(hitsList, {[1] = L, [2] = eHrp})
            end
        end
        if primaryPart and #hitsList > 0 then
            pcall(function()
                w:FireServer(0.16, 1)
                local okG, Global = pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("Global")) end)
                if okG and Global and Global.SendHitsToServer then
                    Global.SendHitsToServer(primaryPart, hitsList)
                else
                    D:FireServer(primaryPart, hitsList)
                end
            end)
        end
        return
    end
    local _lastWAttack = 0
    function W.Attack(self, target)
        local now = os.clock()
        if now - _lastWAttack < (getgenv().Config_FastAttackSpeed or 0.15) then return end
        _lastWAttack = now
        pcall(function() _G.FastAttack = os.time() end)
        if not getgenv()._FA_Worker then
            pcall(function() h:Attack() end)
        end
    end
    CombatController = {GRAB = true, GRAB_DISTANCE = 300, MAX_ATTACK_DURATION = 2, MAX_ATTACK_DURATION_2 = 60, LEVITATE_TIME = 0, CurrentIndex = 1}
-- [CHỐNG VA CHẠM / GIẬT CỤC: NOCLIP LIÊN TỤC TRÊN STEPPED CHO PLAYER CHARACTER]
-- [UPDATE 30: BROADPHASE AOE HITBOX EXTENSION (18-25 STUDS REACH)]
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local lp = game.Players.LocalPlayer
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                if not hrp:FindFirstChild("Buddha") then
                    local f = Instance.new("Folder")
                    f.Name = "Buddha"
                    f.Parent = hrp
                end
                -- Set scale 6.5 so Buddha broadphase box reaches 35+ studs down (covers 18-25 studs hover height)
                hrp:SetAttribute("HrpSizeScale", Vector3.new(6.5, 6.5, 6.5))
            end
        end)
    end
end)

if getgenv()._GodmaxNoclipConn then
    pcall(function() getgenv()._GodmaxNoclipConn:Disconnect() end)
    getgenv()._GodmaxNoclipConn = nil
end
getgenv()._GodmaxNoclipConn = game:GetService("RunService").Stepped:Connect(function()
    local lp = game.Players.LocalPlayer
    local char = lp and lp.Character
    if char then
        for _, p in ipairs(char:GetChildren()) do
            if p:IsA("BasePart") and p.CanCollide then
                p.CanCollide = false
            end
        end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:FindFirstChild("GodmaxFloat") then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and not hum.PlatformStand then
                hum.PlatformStand = true
            end
        end
    end
end)
getgenv().ScriptStorage = ScriptStorage
getgenv().CombatController = CombatController

    LastFound = os.time()
  function CombatController.Grab(h)
         pcall(sethiddenproperty, game.Players.LocalPlayer, 'SimulationRadius', math.huge)
         if not CombatController.GRAB or GrabDebounce == os.time() then return end
         GrabDebounce = os.time()
         local X, w = Vector3.zero, 0
         ForcePosition = nil
         local D = {}
         for y, y in Services.Workspace.Enemies:GetChildren() do
             local _nameOk = (y.Name == h) or (CombatController.MobNameMatches and CombatController.MobNameMatches(y.Name, h))
             if _nameOk then
                 if y:FindFirstChildOfClass('Humanoid') and y:FindFirstChild("HumanoidRootPart") and y.Humanoid.Health > 0 then
                     local h = y.HumanoidRootPart.Position
                     local _ownerPart = y.PrimaryPart or y:FindFirstChild("HumanoidRootPart")
                     local _owned = false
                     pcall(function() _owned = isnetworkowner(_ownerPart) end)
                     if h and _owned then
                         if not ForcePosition or CaculateDistance(h, ForcePosition) < CombatController.GRAB_DISTANCE then
                             w = w + 1
                             y:SetAttribute("OldPosition", y:GetAttribute('OldPosition') or h)
                             X = X + h
                             ForcePosition = ForcePosition or h
                             table.insert(D, y)
                         end
                     end
                 end
             end
         end
         if w == 0 then return end
         X = CFrame.new(X / w)
         -- Đợt 2: vét thêm quái cùng loại trong 300 quanh tâm gom (bãi rộng như Raider)
         pcall(function()
             for _, y in ipairs(Services.Workspace.Enemies:GetChildren()) do
                 local _nameOk = (y.Name == h) or (CombatController.MobNameMatches and CombatController.MobNameMatches(y.Name, h))
                 if _nameOk and not table.find(D, y) then
                     if y:FindFirstChildOfClass('Humanoid') and y:FindFirstChild("HumanoidRootPart") and y.Humanoid.Health > 0 then
                         local _ownerPart = y.PrimaryPart or y:FindFirstChild("HumanoidRootPart")
                         local _owned = false
                         pcall(function() _owned = isnetworkowner(_ownerPart) end)
                         if _owned and (y.HumanoidRootPart.Position - X.Position).Magnitude <= 300 then
                             y:SetAttribute("OldPosition", y:GetAttribute('OldPosition') or y.HumanoidRootPart.Position)
                             table.insert(D, y)
                         end
                     end
                 end
             end
         end)
         table.foreach(D, function(h, h)
             pcall(function()
                 if not h or not h.Parent then return end
                 if h:GetAttribute("IgnoreGrab") then return end
                 if (h:GetAttribute("FailureCount") or 0) > 7 then return end
                 local w = h:FindFirstChild("HumanoidRootPart")
                 if not w then return end
                local D = w:FindFirstChild('FarmingVelocity')
                if not D then
                    D = Instance.new('BodyVelocity')
                    D.Name = 'FarmingVelocity'
                    D.MaxForce = Vector3.new(4000, 4000, 4000)
                    D.Parent = w
                end
                D.Velocity = Vector3.new(0, 0, 0)
                local D = w:FindFirstChild("FarmingPosition")
                if not D then
                    D = Instance.new("BodyPosition")
                    D.Name = 'FarmingPosition'
                    D.MaxForce = Vector3.new(4000, 4000, 4000)
                    D.P = 4.12
                    D.D = 1000
                    D.Parent = w
                end
                 h:SetAttribute('IsGrabbed', true)
                 h.HumanoidRootPart.CFrame = X
                 h:SetAttribute("MidPoint", X)
             end)
         end)
    end
    function Sort1(h) return h and h:FindFirstChild("HumanoidRootPart") and math.floor(CaculateDistance(h.HumanoidRootPart.CFrame)) end
    ScriptStorage.DenseCampCache = ScriptStorage.DenseCampCache or {}

    function CombatController.GetAnchorFloorY(anchorPos)
        if not anchorPos then return 70 end
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Blacklist
        rayParams.FilterDescendantsInstances = {game.Players.LocalPlayer.Character, workspace.Enemies}
        local origin = Vector3.new(anchorPos.X, anchorPos.Y + 25, anchorPos.Z)
        local hit = workspace:Raycast(origin, Vector3.new(0, -60, 0), rayParams)
        if hit then
            -- A lower room can be hit through thin floors; use the mob's spawn level.
            if anchorPos.Y-hit.Position.Y>18 then return anchorPos.Y end
            return hit.Position.Y + 2.5
        end
        return anchorPos.Y
    end

    -- [FIX TWEEN RAIDER/etc: quest trả tên ngắn "Raider" nhưng Enemies/MobRegions key tên dài "Raider [Lv. 700]"]
    -- Chỉ sửa đường tween/tìm quái, không đụng Black Leg / mastery check.
    CombatController._mobKeyCache = CombatController._mobKeyCache or {}
    function CombatController.StripLevel(name)
        local s = tostring(name or "")
        s = s:gsub("%s*%[Lv%.?%s*%d+%]%s*", ""):gsub("^%s+", ""):gsub("%s+$", "")
        return s
    end
    -- So tên CHẶT: chỉ khớp khi cùng tên gốc (bỏ hậu tố [Lv.], không phân biệt hoa thường/số nhiều).
    -- CẤM substring/prefix ("Bandit" không được khớp "Sky Bandit").
    function CombatController.MobNameMatches(fullName, wantName)
        if not fullName or not wantName then return false end
        if fullName == wantName then return true end
        local a, b = tostring(fullName), tostring(wantName)
        if a == b then return true end
        local sa = string.lower(CombatController.StripLevel(a))
        local sb = string.lower(CombatController.StripLevel(b))
        if sa == sb then return true end
        -- Xử lý viết tắt UI Blox Fruits: "mil. soldier" -> "military soldier", "mil. spy" -> "military spy"
        sa = sa:gsub("^mil%.?%s*", "military ")
        sb = sb:gsub("^mil%.?%s*", "military ")
        if sa == sb then return true end
        -- số nhiều: "Raiders" vs "Raider"
        if sa == sb .. "s" or sb == sa .. "s" then return true end
        return false
    end
    function CombatController.ResolveMobKey(wantName)
        if not wantName then return nil end
        wantName = tostring(wantName)
        local cache = CombatController._mobKeyCache
        if cache[wantName] then return cache[wantName] end
        -- 1. khớp chính xác đã là tốt nhất
        if ScriptStorage.MobRegions and ScriptStorage.MobRegions[wantName] then
            cache[wantName] = wantName return wantName
        end
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies and enemies:FindFirstChild(wantName) then
            cache[wantName] = wantName return wantName
        end
        -- 2. quét key MobRegions (tên dài có [Lv.]) tìm cái match tên ngắn
        if ScriptStorage.MobRegions then
            for k, _ in pairs(ScriptStorage.MobRegions) do
                if CombatController.MobNameMatches(k, wantName) then
                    cache[wantName] = k return k
                end
            end
        end
        -- 3. quét quái đang spawn thật
        if enemies then
            for _, m in ipairs(enemies:GetChildren()) do
                if m:IsA("Model") and CombatController.MobNameMatches(m.Name, wantName) then
                    cache[wantName] = m.Name
                    -- cache luôn MobRegions cho key dài này nếu chưa có
                    return m.Name
                end
            end
        end
        -- 4. quét folder spawn gốc
        local folder = game:GetService("ReplicatedStorage"):FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
        if folder then
            for _, c in ipairs(folder:GetChildren()) do
                if CombatController.MobNameMatches(c.Name, wantName) or CombatController.MobNameMatches(tostring(c), wantName) then
                    cache[wantName] = c.Name return c.Name
                end
            end
        end
        return wantName
    end

    -- Bán kính gom theo camp thật: lấy radius của camp chứa anchor (+30),
    -- fallback công thức cũ để không kéo xuyên bãi.
    function CombatController.GetGrabRadius(targetName, anchorPos, isQuestActive)
        local subCamps = CombatController.GetSubCamps and CombatController.GetSubCamps(targetName)
        if subCamps and #subCamps > 0 and anchorPos then
            local best, bd = nil, math.huge
            for _, c in ipairs(subCamps) do
                if c.center then
                    local d = (c.center - anchorPos).Magnitude
                    if d < bd then bd = d best = c end
                end
            end
            if best and bd <= (best.radius or 250) + 120 then
                return math.min(300, math.max(260, (best.radius or 220) + 30))
            end
        end
        return 280
    end

    -- Map tên tool melee ingame ("Water Kung Fu", "Dark Step"...) về tên nội bộ ("Fishman Karate", "Black Leg"...)
    function CombatController.MeleeInternalName(toolName)
        if not toolName then return nil end
        local label = tostring(toolName)
        if label:find("Dark Step") or label:find("Black Leg") then return "Black Leg" end
        if label:find("Water Kung") or label:find("Fishman Karate") then return "Fishman Karate" end
        if label:find("Dragon Breath") or label:find("Dragon Claw") then return "Dragon Claw" end
        if label:find("Electric Claw") then return "Electric Claw" end
        if label:find("Electro") or label:find("Electric") then return "Electro" end
        if label:find("Superhuman") then return "Superhuman" end
        if label:find("Death Step") then return "Death Step" end
        if label:find("Sharkman") then return "Sharkman Karate" end
        if label:find("Dragon Talon") then return "Dragon Talon" end
        if label:find("Godhuman") then return "Godhuman" end
        if label:find("Sanguine") then return "SanguineArt" end
        -- Fallback mo: so khong phan biet hoa/thuong, dau cach, ky tu la
        -- (vd tool ten "Super Human" van map ve "Superhuman")
        local norm = label:lower():gsub("[^%w]", "")
        local styles = {"Black Leg", "Electro", "Fishman Karate", "Dragon Claw", "Superhuman", "Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon", "Godhuman", "SanguineArt"}
        for _, s in ipairs(styles) do
            if norm == s:lower():gsub("[^%w]", "") then return s end
        end
        return label
    end
    -- Trang bị đúng style theo tên nội bộ (tool ingame đặt tên khác, vd. "Water Kung Fu")
    function CombatController.EquipMeleeStyle(internalName)
        if not internalName or internalName == "" then return false end
        local LP = game.Players.LocalPlayer
        local held = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
        if held and CombatController.MeleeInternalName(held.Name) == internalName then return true end
        for _, cont in ipairs({ LP.Character, LP:FindFirstChild("Backpack") }) do
            if cont then
                for _, t in ipairs(cont:GetChildren()) do
                    if t:IsA("Tool") and t.Name ~= "Tool" and CombatController.MeleeInternalName(t.Name) == internalName then
                        local ok = false
                        pcall(function()
                            LP.Character:WaitForChild("Humanoid"):EquipTool(t)
                            ok = true
                        end)
                        if ok then return true end
                    end
                end
            end
        end
        return false
    end

    -- [DANH SÁCH TỌA ĐỘ ĐIỂM FARM / LỬA TRẠI CỐ ĐỊNH CHO TỪNG BÃI QUÁI]
    CombatController.FixedFarmSpots = {
        ["Mercenary"] = {
            {center = Vector3.new(-960, 73, 1691), floorY = 72.4, name = "Lua Trai Nam"},
            {center = Vector3.new(-1095, 73, 1154), floorY = 71.9, name = "Lua Trai Bac"},
        }
    }

    -- [MOB-SPECIFIC ATTACK HEIGHT OVERRIDE]
    -- Một số mob cần hover thấp hơn (ví dụ Vampire trong nhà/hang) để hit được
    CombatController.MobAttackHeightOverride = {
        ["Vampire"] = 15, -- Vampire trong hang/nhà, ép tuyệt đối tối đa 15 studs
    }

    CombatController.SubCampsCache = CombatController.SubCampsCache or {}
    
    -- [HỆ THỐNG TỰ ĐỘNG CHIA 2 ĐỢT CHO BÃI QUÁI RỘNG (SMART 2-WAVE DUAL-CAMP)]
    function CombatController.GetSubCamps(mobName)
        if not mobName then return {} end
        if CombatController.FixedFarmSpots and CombatController.FixedFarmSpots[mobName] then
            return CombatController.FixedFarmSpots[mobName]
        end
        if CombatController.SubCampsCache[mobName] then
            return CombatController.SubCampsCache[mobName]
        end
        local _rKey = (CombatController.ResolveMobKey and CombatController.ResolveMobKey(mobName)) or mobName
        local spawnList = ScriptStorage.MobRegions and (ScriptStorage.MobRegions[mobName] or ScriptStorage.MobRegions[_rKey])
        if not spawnList or #spawnList == 0 then
            local folder = game:GetService("ReplicatedStorage"):FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
            if folder then
                spawnList = {}
                for _, c in ipairs(folder:GetChildren()) do
                    if c.Name == mobName or tostring(c) == mobName or c.Name == _rKey
                        or (CombatController.MobNameMatches and (CombatController.MobNameMatches(c.Name, mobName) or CombatController.MobNameMatches(tostring(c), mobName))) then
                        table.insert(spawnList, c.CFrame)
                    end
                end
                if #spawnList > 0 then
                    ScriptStorage.MobRegions = ScriptStorage.MobRegions or {}
                    ScriptStorage.MobRegions[mobName] = spawnList
                    if _rKey ~= mobName then ScriptStorage.MobRegions[_rKey] = spawnList end
                end
            end
        end
        if not spawnList or #spawnList == 0 then return {} end

        local points = {}
        for _, p in ipairs(spawnList) do
            local pos = typeof(p) == "CFrame" and p.Position or p
            table.insert(points, pos)
        end

        local function centroid(pts)
            local s = Vector3.zero
            for _, pt in ipairs(pts) do s = s + pt end
            return s / #pts
        end

        -- Tách bãi rộng thành 2 cụm theo cặp seed xa nhất; bãi hẹp (<=180) giữ 1 camp
        local clusters = {}
        do
            local n = #points
            local s1, s2, far = points[1], points[1], 0
            for i = 1, n do
                for j = i + 1, n do
                    local d = (points[i] - points[j]).Magnitude
                    if d > far then far = d s1, s2 = points[i], points[j] end
                end
            end
            if n <= 1 or far <= 180 then
                local cent = centroid(points)
                clusters = {
                    {
                        center = cent,
                        spawns = points,
                        name = "Toàn Bãi",
                        floorY = CombatController.GetAnchorFloorY(cent),
                        radius = 220,
                        isMultiWave = false
                    }
                }
            else
                local g1, g2 = {}, {}
                for _, pt in ipairs(points) do
                    if (pt - s1).Magnitude <= (pt - s2).Magnitude then
                        table.insert(g1, pt)
                    else
                        table.insert(g2, pt)
                    end
                end
                if #g1 == 0 then g1 = { s1 } end
                if #g2 == 0 then g2 = { s2 } end
                local c1, c2 = centroid(g1), centroid(g2)
                local function campRadius(c, pts)
                    local m = 0
                    for _, pt in ipairs(pts) do
                        local d = (pt - c).Magnitude
                        if d > m then m = d end
                    end
                    return math.max(220, m + 40)
                end
                clusters = {
                    {
                        center = c1,
                        spawns = g1,
                        name = "Đợt 1",
                        floorY = CombatController.GetAnchorFloorY(c1),
                        radius = campRadius(c1, g1),
                        isMultiWave = true
                    },
                    {
                        center = c2,
                        spawns = g2,
                        name = "Đợt 2",
                        floorY = CombatController.GetAnchorFloorY(c2),
                        radius = campRadius(c2, g2),
                        isMultiWave = true
                    },
                }
            end
        end

        CombatController.SubCampsCache[mobName] = clusters
        return clusters
    end

    function CombatController.GetBestSubCamp(mobName, currentAnchor)
        local subCamps = CombatController.GetSubCamps(mobName)
        if #subCamps == 0 then return nil end
        if #subCamps == 1 then return subCamps[1] end

        local campCounts = {}
        for i, cl in ipairs(subCamps) do
            campCounts[i] = 0
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                local _mc = CombatController.MobNameMatches and CombatController.MobNameMatches(mob.Name, mobName)
                if (mob.Name == mobName or _mc) and mob:FindFirstChildOfClass("Humanoid") and mob.Humanoid.Health > 0 then
                    local mhrp = mob:FindFirstChild("HumanoidRootPart")
                    if mhrp and (mhrp.Position - cl.center).Magnitude <= (cl.radius or 160) then
                        campCounts[i] = campCounts[i] + 1
                    end
                end
            end
        end

        -- 1. Nếu Cụm hiện tại vẫn còn quái sống (>= 1): Ở lại đấm dứt điểm nốt đợt này!
        if currentAnchor then
            for i, cl in ipairs(subCamps) do
                local campR = (cl.radius or 250) + 40
                if (cl.center - currentAnchor).Magnitude < campR then
                    if campCounts[i] >= 1 then
                        return cl
                    end
                end
            end
        end

        -- 2. Nếu Cụm hiện tại đã sạch quái: Chuyển sang Cụm kia (Đợt tiếp theo) có quái sống nhiều nhất!
        local bestCamp = nil
        local maxCount = 0
        for i, cl in ipairs(subCamps) do
            local campR = (cl.radius or 250) + 40
            local isCurrent = currentAnchor and ((cl.center - currentAnchor).Magnitude < campR)
            if not isCurrent and campCounts[i] > maxCount then
                maxCount = campCounts[i]
                bestCamp = cl
            end
        end

        if not bestCamp then
            for i, cl in ipairs(subCamps) do
                if campCounts[i] > maxCount then
                    maxCount = campCounts[i]
                    bestCamp = cl
                end
            end
        end

        return bestCamp or subCamps[1]
    end

    function CombatController.GetDenseCampCenter(mobName)
        if not mobName then return nil end
        if ScriptStorage.DenseCampCache[mobName] then
            return ScriptStorage.DenseCampCache[mobName]
        end
        local _rKey2 = (CombatController.ResolveMobKey and CombatController.ResolveMobKey(mobName)) or mobName
        local spawnList = ScriptStorage.MobRegions and (ScriptStorage.MobRegions[mobName] or ScriptStorage.MobRegions[_rKey2])
        if not spawnList or #spawnList == 0 then
            -- Fallback 1: Quét trực tiếp từ FortBuilderReplicatedSpawnPositionsFolder
            local folder = game:GetService("ReplicatedStorage"):FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
            if folder then
                spawnList = {}
                for _, c in ipairs(folder:GetChildren()) do
                    if c.Name == mobName or tostring(c) == mobName or c.Name == _rKey2
                        or (CombatController.MobNameMatches and (CombatController.MobNameMatches(c.Name, mobName) or CombatController.MobNameMatches(tostring(c), mobName))) then
                        table.insert(spawnList, c.CFrame)
                    end
                end
                if #spawnList > 0 then
                    ScriptStorage.MobRegions = ScriptStorage.MobRegions or {}
                    ScriptStorage.MobRegions[mobName] = spawnList
                end
            end
        end

        if not spawnList or #spawnList == 0 then
            -- Fallback 2: Quét từ _WorldOrigin.EnemySpawns
            local origin = workspace:FindFirstChild("_WorldOrigin")
            local eSpawns = origin and origin:FindFirstChild("EnemySpawns")
            if eSpawns then
                spawnList = {}
                for _, s in ipairs(eSpawns:GetChildren()) do
                    if s.Name:find(mobName) then
                        table.insert(spawnList, s.CFrame)
                    end
                end
            end
        end

        if not spawnList or #spawnList == 0 then return nil end
        if #spawnList == 1 then
            local p = spawnList[1]
            local pos = typeof(p) == "CFrame" and p.Position or p
            ScriptStorage.DenseCampCache[mobName] = pos
            return pos
        end

        local bestCenter = nil
        local maxNearby = -1

        for _, p1 in ipairs(spawnList) do
            local pos1 = typeof(p1) == "CFrame" and p1.Position or p1
            local count = 0
            local sumX, sumY, sumZ = 0, 0, 0
            for _, p2 in ipairs(spawnList) do
                local pos2 = typeof(p2) == "CFrame" and p2.Position or p2
                if (pos1 - pos2).Magnitude <= 300 then
                    count = count + 1
                    sumX = sumX + pos2.X
                    sumY = sumY + pos2.Y
                    sumZ = sumZ + pos2.Z
                end
            end
            if count > maxNearby then
                maxNearby = count
                bestCenter = Vector3.new(sumX / count, sumY / count, sumZ / count)
            end
        end

        if not bestCenter and #spawnList > 0 then
            local sumX, sumY, sumZ = 0, 0, 0
            for _, p in ipairs(spawnList) do
                local pos = typeof(p) == "CFrame" and p.Position or p
                sumX = sumX + pos.X; sumY = sumY + pos.Y; sumZ = sumZ + pos.Z
            end
            bestCenter = Vector3.new(sumX / #spawnList, sumY / #spawnList, sumZ / #spawnList)
        end

        ScriptStorage.DenseCampCache[mobName] = bestCenter
        return bestCenter
    end
    -- Linear selection: prioritize a dense camp, then nearest distance; no full enemy sort.
    function CombatController.IsFarmCandidate(model, wanted)
        local enemies = workspace:FindFirstChild("Enemies")
        if not enemies or not model or model.Parent ~= enemies or not model:IsA("Model") then return false end
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local root = model:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then return false end
        if root.Position.Magnitude <= 100 or root.Position.Y <= -3500 then return false end
        if (tonumber(model:GetAttribute("FailureCount")) or 0) >= 3 then return false end
        if tick() < (tonumber(getgenv().KaitunNoPrisonerUntil) or 0)
            and model.Name:lower():find("prisoner", 1, true) then return false end
        if type(wanted) == "table" then
            for _, name in ipairs(wanted) do
                if CombatController.MobNameMatches(model.Name, name) then return true end
            end
            return false
        end
        return CombatController.MobNameMatches(model.Name, wanted)
    end
    function CombatController.Search(h)
        local enemies = workspace:FindFirstChild("Enemies")
        if not enemies then return nil end
        local mobName = type(h) == "table" and h[1] or h
        local camp = CombatController.GetBestSubCamp and CombatController.GetBestSubCamp(mobName, CombatController._fixedAnchorPos)
        local dense = camp and camp.center or (CombatController.GetDenseCampCenter and CombatController.GetDenseCampCenter(mobName))
        local best, bestGroup, bestDistance = nil, math.huge, math.huge
        for _, model in ipairs(enemies:GetChildren()) do
            if CombatController.IsFarmCandidate(model, h) then
                local root = model:FindFirstChild("HumanoidRootPart")
                local group = dense and (root.Position - dense).Magnitude > 320 and 1 or 0
                local distance = Sort1(model) or math.huge
                if group < bestGroup or (group == bestGroup and distance < bestDistance) then
                    best, bestGroup, bestDistance = model, group, distance
                end
            end
        end
        return best
    end
    BossNames = {
        ["rip_indra"] = true, ["rip_indra True Form"] = true, ["Dough King"] = true, ["Cake Prince"] = true, ["Longma"] = true,
        ["Cake Queen"] = true, ["Beautiful Pirate"] = false, ["Captain Elephant"] = true, ["Hydra Leader"] = false,
        ["Darkbeard"] = true, ["Core"] = true, ["Don Swan"] = true, ["Saber Expert"] = true,
        ["Jeremy"] = true, ["Ice Admiral"] = true, ["Cursed Captain"] = true, ["Mob Leader"] = true,
        ["Tyrant of the Skies"] = true,
    }
    function CombatController.IsBoss(target)
        if not target then return false end
        local name = typeof(target) == "Instance" and target.Name or tostring(target)
        name = CombatController.StripLevel and CombatController.StripLevel(name) or name
        return BossNames[name] ~= nil or (BossesOrderLevel and BossesOrderLevel[name] ~= nil) or (BossesOrderWL and BossesOrderWL[name] ~= nil) or (SpecialBossesOrder and SpecialBossesOrder[name] ~= nil)
    end
    function CombatController.FindAliveMob(wantName, preferredPos)
        if not wantName then return nil end
        local enemies = workspace:FindFirstChild("Enemies")
        if not enemies then return nil end
        local best = nil
        local bestDist = math.huge
        local refPos = preferredPos
        if not refPos then
            local char = LocalPlayer.Character
            local myHrp = char and char:FindFirstChild("HumanoidRootPart")
            refPos = myHrp and myHrp.Position
        end
        local list = enemies:GetChildren()
        for _, m in ipairs(list) do
            if CombatController.IsFarmCandidate(m, wantName) and m ~= LocalPlayer.Character then
                local isMatch = false
                if type(wantName) == "table" then
                    for _, w in ipairs(wantName) do
                        if m.Name == w or (CombatController.MobNameMatches and CombatController.MobNameMatches(m.Name, w)) then
                            isMatch = true
                            break
                        end
                    end
                else
                    isMatch = (m.Name == wantName) or (CombatController.MobNameMatches and CombatController.MobNameMatches(m.Name, wantName))
                end
                if isMatch then
                    local hum = m:FindFirstChildOfClass("Humanoid")
                    local hrp = m:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and hrp and hrp.Position.Magnitude > 100 and hrp.Position.Y > -3500 then
                        local d = refPos and (hrp.Position - refPos).Magnitude or 0
                        if d < bestDist then
                            bestDist = d
                            best = m
                        end
                    end
                end
            end
        end
        return best
    end
    function CombatController.FindEnemyByName(wantName)
        if not wantName then return nil end
        local containers = {}
        if workspace:FindFirstChild("Enemies") then table.insert(containers, workspace.Enemies) end
        if workspace:FindFirstChild("Characters") then table.insert(containers, workspace.Characters) end
        for _, container in ipairs(containers) do
            for _, m in ipairs(container:GetChildren()) do
                if m:IsA("Model") and m ~= LocalPlayer.Character and (m.Name == wantName or (CombatController.MobNameMatches and CombatController.MobNameMatches(m.Name, wantName))) then
                    local hum = m:FindFirstChildOfClass("Humanoid")
                    local hrp = m:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and hrp and m:IsDescendantOf(workspace) and hrp.Position.Magnitude > 100 and hrp.Position.Y > -3500 then
                        return m
                    end
                end
            end
        end
        local directW = workspace:FindFirstChild(wantName)
        if directW and directW:IsA("Model") and directW ~= LocalPlayer.Character then
            local hum = directW:FindFirstChildOfClass("Humanoid")
            local hrp = directW:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp and hrp.Position.Magnitude > 100 and hrp.Position.Y > -3500 then
                return directW
            end
        end
        return nil
    end
    function CombatController.FindTopPriorityBoss()
        local priorityList = {
            "Dough King",
            "rip_indra True Form",
            "rip_indra",
            "Tyrant of the Skies"
        }
        for _, bName in ipairs(priorityList) do
            local found = CombatController.FindEnemyByName(bName)
            if found then return found, found.Name end
        end
        return nil
    end
    function CombatController.FindCakePrince()
        local containers = {}
        if workspace:FindFirstChild("Enemies") then table.insert(containers, workspace.Enemies) end
        if workspace:FindFirstChild("Characters") then table.insert(containers, workspace.Characters) end
        table.insert(containers, workspace)
        for _, c in ipairs(containers) do
            for _, m in ipairs(c:GetChildren()) do
                if m:IsA("Model") and m ~= LocalPlayer.Character then
                    local n = m.Name:lower()
                    if n:find("cake prince") or n:find("dough king") then
                        local hum = m:FindFirstChildOfClass("Humanoid")
                        local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Torso") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Head") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
                        if (not hum or hum.Health > 0) and root then
                            return m, m.Name
                        end
                    end
                end
            end
        end
        return nil
    end
    function CombatController.FindCakeBoss()
        return CombatController.FindCakePrince()
    end
    function CombatController.StopCombat()
        CombatController._abortCombat = true
        CombatController._fixedAnchorPos = nil
        CombatController._lastMobTarget = nil
        CombatController._lastTweenTarget = nil
        CombatController._lastTweenTime = 0
        if TweenController and TweenController.StopMovement then
            TweenController.StopMovement()
        end
    end
    function CombatController.Attack(h, X, w, D)
        if _G.Stop or getgenv().YamiPaused then return end
        if _G.ActiveMeleeQuest or CombatController._abortCombat then
            CombatController._abortCombat = nil
            if TweenController and TweenController.StopMovement then
                TweenController.StopMovement()
            end
            return
        end
        pcall(AutoSaveCurrentIslandSpawn)
        local MonResult = nil
        if ScriptStorage.Tools["Sweet Chalice"] and getsenv(game.ReplicatedStorage.GuideModule)["_G"]['InCombat'] then
            TweenController.Create(Vector3.new(0, 0, 0))
            return
        end
        sethiddenproperty(game.Players.LocalPlayer, 'SimulationRadius', math.huge)
        h = (type(h) == "string" or typeof(h) == "Instance") and {h} or (h or {})
        for y, L in (h) do
            if _G.ActiveMeleeQuest or CombatController._abortCombat then
                CombatController._abortCombat = nil
                if TweenController and TweenController.StopMovement then
                    TweenController.StopMovement()
                end
                break
            end
            local b = tostring(L)
            if (b == 'Deandre' or b == "Urban" or b == "Diablo") and (os.time() - (LastFire12 or 0)) > 180 then
                LastFire12 = os.time()
                Remotes.CommF_:InvokeServer("EliteHunter")
            end
            if X then
                local b = GetMonAsSortedRange()[1]
                local C = b and b:FindFirstChild('HumanoidRootPart') and b.HumanoidRootPart.Position
                if C and CaculateDistance(C) < w then MonResult = b end
            else
                MonResult = (typeof(L) == "Instance" and L) or (CombatController.FindAliveMob and CombatController.FindAliveMob(L, CombatController._fixedAnchorPos))
                if not MonResult then
                    MonResult = CombatController.Search(h)
                end
                if MonResult and L == "Don Swan" then
                    MonResult:SetAttribute("IgnoreGrab", nil)
                    MonResult:SetAttribute("FailureCount", 0)
                end
            end
            -- Nếu quái chưa spawn/streamed in: bay tới bãi quái (GetBestSubCamp / _fixedAnchorPos) để load quái và đợi spawn
            if not MonResult then
                local qMob = ParseCurrentQuest and ParseCurrentQuest()
                local bestCamp = CombatController.GetBestSubCamp and CombatController.GetBestSubCamp(b)
                local waitPos = (bestCamp and bestCamp.center) or CombatController._fixedAnchorPos
                if waitPos or (qMob and (qMob == b or qMob == (b .. "s") or b:find(qMob) or qMob:find(b))) then
                    if waitPos then
                        local _fy = (bestCamp and bestCamp.floorY) or (CombatController.GetAnchorFloorY and CombatController.GetAnchorFloorY(waitPos)) or waitPos.Y
                        local _ah = (type(attackHeight)=="number") and attackHeight or (getgenv()._kaitun_attackHeight or 15)
                        TweenController.Create(CFrame.new(waitPos.X, _fy + _ah, waitPos.Z))
                    end
                    local tW = os.time() + (waitPos and 10 or 35)
                    while os.time() < tW and not MonResult do
                        task.wait(0.05)
                        if _G.Stop or _G.ActiveMeleeQuest or CombatController._abortCombat then break end
                        MonResult = (CombatController.FindAliveMob and CombatController.FindAliveMob(h, waitPos)) or (CombatController.Search and CombatController.Search(h))
                    end
                end
            end
            if MonResult then
                LastFound = os.time()
                -- Don Swan o phong kin: dung ngoai (>300m tu boss) thi tween vao diem
                -- trong phong truoc, khong tween thang xuyen tuong. Vao roi (gan boss) thi danh.
                do
                    local _swan = (MonResult and MonResult.Name == "Don Swan") and MonResult or nil
                    local _shum = _swan and _swan:FindFirstChildOfClass("Humanoid")
                    local _bhrp = _swan and _swan:FindFirstChild("HumanoidRootPart")
                    local _phrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if _shum and _shum.Health > 0 and _bhrp and _phrp
                        and (_phrp.Position - _bhrp.Position).Magnitude > 300 then
                        TweenController.Create(CFrame.new(2284.91, 20, 865.48))
                        continue
                    end
                end
                -- Cake Prince / Dough King o Mirror Dimension (Y > 3500 hoac Y < -100):
                -- Dung ngoai thi tween qua cong BigMirror truoc
                do
                    local _isKataBoss = MonResult and (MonResult.Name == "Cake Prince" or MonResult.Name == "Dough King" or (CombatController.MobNameMatches and (CombatController.MobNameMatches(MonResult.Name, "Cake Prince") or CombatController.MobNameMatches(MonResult.Name, "Dough King"))))
                    local _khum = _isKataBoss and MonResult:FindFirstChildOfClass("Humanoid")
                    local _khrp = _isKataBoss and MonResult:FindFirstChild("HumanoidRootPart")
                    local _phrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if _khum and _khum.Health > 0 and _khrp and _phrp and (_khrp.Position.Y > 3500 or _khrp.Position.Y < -100) and (_phrp.Position.Y < 3500 and _phrp.Position.Y > -50) then
                        local gateCF = CFrame.new(-2151.82, 149.32, -12404.9)
                        TweenController.Create(gateCF)
                        if (_phrp.Position - gateCF.Position).Magnitude <= 20 then
                            pcall(function()
                                local bm = workspace.Map:FindFirstChild("CakeLoaf")
                                bm = bm and bm:FindFirstChild("BigMirror")
                                local mainPart = bm and bm:FindFirstChild("Main")
                                if mainPart and firetouchinterest then
                                    firetouchinterest(_phrp, mainPart, 0)
                                    task.wait(0.1)
                                    firetouchinterest(_phrp, mainPart, 1)
                                end
                            end)
                            task.wait(0.5)
                        end
                        continue
                    end
                end
                local h, w = 0, os.time()
                local w, b = 0, os.time()
                local wasQuestActive = false
                while task.wait() do
                    if _G.Stop or _G.ActiveMeleeQuest or CombatController._abortCombat then
                        if TweenController and TweenController.StopMovement then
                            TweenController.StopMovement()
                        end
                        break
                    end
                    if not MonResult then break end
                    
                    if ParseCurrentQuest() then
                        wasQuestActive = true
                    end

                    -- [ƯU TIÊN TUYỆT ĐỐI MUA ELECTRIC CLAW / MELEE CHƯA SỞ HỮU]:
                    if SeaIndex == 3 then
                        local electroMas = GetTrueMastery and GetTrueMastery("Electro") or 0
                        local hasElectricClaw = ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0
                        local liveBeli = (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Beli") and LocalPlayer.Data.Beli.Value) or ScriptStorage.PlayerData.Beli or 0
                        local liveFrags = (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Fragments") and LocalPlayer.Data.Fragments.Value) or ScriptStorage.PlayerData.Fragments or 0
                        if electroMas >= 400 and liveBeli >= 3000000 and liveFrags >= 5000 and not hasElectricClaw then
                            if J and J.AbandonQuest and ParseCurrentQuest and ParseCurrentQuest() then
                                pcall(J.AbandonQuest)
                            end
                            if TweenController and TweenController.StopMovement then
                                TweenController.StopMovement()
                            end
                            CombatController._abortCombat = true
                            break
                        end
                    end

                    -- [Ưu tiên TUYỆT ĐỐI cho: Dough King, rip_indra True Form, Tyrant of the Skies]:
                    if SeaIndex == 3 and CombatController and CombatController.FindTopPriorityBoss then
                        local prioBoss, prioBossName = CombatController.FindTopPriorityBoss()
                        local isFightingThisPrioBoss = prioBoss and MonResult and (MonResult == prioBoss or MonResult.Name == prioBoss.Name or (CombatController.MobNameMatches and CombatController.MobNameMatches(MonResult.Name, prioBoss.Name)))
                        if prioBoss and not isFightingThisPrioBoss then
                            warn("[Sea3 Priority Boss] Phat hien " .. tostring(prioBossName) .. " xuat hien -> Dung combat hien tai de danh " .. tostring(prioBossName) .. " truoc!")
                            if J and J.AbandonQuest and ParseCurrentQuest and ParseCurrentQuest() then
                                pcall(J.AbandonQuest)
                            end
                            if TweenController and TweenController.StopMovement then
                                TweenController.StopMovement()
                            end
                            break
                        end
                    end

                    -- [Ưu tiên TIẾP THEO: Cake Prince (khi KHÔNG có 3 boss ưu tiên trên)]:
                    if SeaIndex == 3 and CombatController and CombatController.FindCakePrince then
                        local prioBoss = CombatController.FindTopPriorityBoss and CombatController.FindTopPriorityBoss()
                        if not prioBoss then
                            local cpBoss, cpName = CombatController.FindCakePrince()
                            local isFightingCP = cpBoss and MonResult and (MonResult == cpBoss or MonResult.Name == "Cake Prince" or (CombatController.MobNameMatches and CombatController.MobNameMatches(MonResult.Name, "Cake Prince")))
                            if cpBoss and not isFightingCP then
                                warn("[Sea3 Cake Prince] Phat hien Cake Prince xuat hien -> Dung combat hien tai de danh Cake Prince!")
                                if J and J.AbandonQuest and ParseCurrentQuest and ParseCurrentQuest() then
                                    pcall(J.AbandonQuest)
                                end
                                if TweenController and TweenController.StopMovement then
                                    TweenController.StopMovement()
                                end
                                break
                            end
                        end
                    end
                    
                    if ScriptStorage.Tools["Sweet Chalice"] and getsenv(game.ReplicatedStorage.GuideModule)["_G"]["InCombat"] then
                        TweenController.Create(Vector3.new(0, 0, 0))
                        return
                    end
                    local C = MonResult:FindFirstChildOfClass('Humanoid')
                    local p = MonResult:FindFirstChild('HumanoidRootPart')
                    if not C or C.Health <= 0 then
                        -- Farm xong 1 con: huy tween cu ngay, khoi giang co khi doi mob/bai
                        TweenController.HoldPosition()
                        local oldName = MonResult and MonResult.Name or ""
                        if oldName == "Don Swan" then Storage:Set("SwanDefeated", true) end
                        
                        local _isBoss = CombatController.IsBoss and (CombatController.IsBoss(oldName) or CombatController.IsBoss(L))
                        if _isBoss then
                            break
                        end

                        if wasQuestActive and not ParseCurrentQuest() then 
                            break 
                        end
                        local pHRP = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        local curAnchor = CombatController._fixedAnchorPos
                        
                        -- TÌM QUÁI TIẾP THEO NGAY LẬP TỨC (ULTRA-FAST MOB DETECTION < 50MS)
                        local nextMon = CombatController.FindAliveMob(oldName, curAnchor) or CombatController.FindAliveMob(L, curAnchor)
                        
                        if not nextMon then
                            -- [RAID FAST ADVANCE]: Trong Raid quái chết không bao giờ hồi sinh, thoát ngay lập tức để chuyển sang đảo tiếp theo!
                            local inRaidCombat = (IsInRaid and IsInRaid()) or (CombatController and CombatController.RaidCenter ~= nil)
                            if inRaidCombat then
                                break
                            end
                            -- Nếu tất cả quái hiện tại đều đang chết (chờ server respawn):
                            -- Bay đến tâm bãi đứng lơ lửng chờ quái respawn
                            local bestCamp = CombatController.GetBestSubCamp and CombatController.GetBestSubCamp(oldName, curAnchor)
                            local waitPos = (bestCamp and bestCamp.center) or curAnchor or (pHRP and pHRP.Position)
                            if waitPos then
                                local _atkH = (type(attackHeight)=="number") and attackHeight or (getgenv()._kaitun_attackHeight or 15)
                                local _fy = (bestCamp and bestCamp.floorY) or (CombatController.GetAnchorFloorY and CombatController.GetAnchorFloorY(waitPos)) or waitPos.Y
                                TweenController.Create(CFrame.new(waitPos.X, _fy + _atkH, waitPos.Z))
                            end
                            
                            -- Vòng lặp phản ứng tức thì (50ms/nhịp, tối đa 20s): Quái vừa xuất hiện là bắt ngay lập tức!
                            local waitStart = os.time()
                            while (os.time() - waitStart) < 20 do
                                task.wait(0.05)
                                if _G.Stop or _G.ActiveMeleeQuest or CombatController._abortCombat then
                                    CombatController._abortCombat = nil
                                    break
                                end
                                if wasQuestActive and not ParseCurrentQuest() then
                                    break
                                end
                                nextMon = CombatController.FindAliveMob(oldName, waitPos) or CombatController.FindAliveMob(L, waitPos)
                                if nextMon then
                                    break
                                end
                            end
                        end
                        
                        if nextMon then
                            MonResult = nextMon
                            CombatController._lastMobTarget = nextMon
                            local mhrp = nextMon:FindFirstChild("HumanoidRootPart")
                            if mhrp then
                                local mobFloorY = (CombatController.GetAnchorFloorY and CombatController.GetAnchorFloorY(mhrp.Position)) or mhrp.Position.Y
                                local _ah = (type(attackHeight)=="number") and attackHeight or (getgenv()._kaitun_attackHeight or 15)
                                local minSafeY = (mhrp.Position.Y < -50 and mhrp.Position.Y - 50) or 20
                                local targetHoverCF = CFrame.new(mhrp.Position.X, math.max(mobFloorY + _ah, minSafeY), mhrp.Position.Z)
                                TweenController.Create(targetHoverCF)
                            end
                            continue
                        else
                            CombatController._fixedAnchorPos = nil
                            CombatController._lastMobTarget = nil
                            break
                        end
                    end
                    local inRaidNow = (IsInRaid and IsInRaid()) or (CombatController.RaidCenter ~= nil)
                    if inRaidNow and CombatController.RaidCenter then
                        CombatController._fixedAnchorPos = CombatController.RaidCenter.Position
                        CombatController._lastMobTarget = MonResult
                    elseif not CombatController._fixedAnchorPos or CombatController._lastMobTarget ~= MonResult then
                        local bestCamp = CombatController.GetBestSubCamp and CombatController.GetBestSubCamp(MonResult.Name, CombatController._fixedAnchorPos)
                        if bestCamp then
                            CombatController._fixedAnchorPos = bestCamp.center
                        else
                            local dense = CombatController.GetDenseCampCenter and CombatController.GetDenseCampCenter(MonResult.Name)
                            if dense and p and (p.Position - dense).Magnitude < 350 then
                                CombatController._fixedAnchorPos = dense
                            else
                                local oldP = MonResult:GetAttribute("OldPosition")
                                if oldP then
                                    CombatController._fixedAnchorPos = oldP
                                elseif p then
                                    local mobY = p.Position.Y
                                    local minSafeY = (SeaIndex == 2 and 65) or (SeaIndex == 3 and 40) or 20
                                    if mobY >= minSafeY or mobY < -50 then
                                        CombatController._fixedAnchorPos = p.Position
                                    end
                                end
                            end
                        end
                        CombatController._lastMobTarget = MonResult
                    end
                    local anchor = CombatController._fixedAnchorPos or (p and p.Position) or Vector3.zero
                    -- [CHỐNG HOVER ĐÁNH GIÓ]: Chỉ dời anchor khi mob THẬT SỰ nằm ngoài toàn bộ bãi quái hiện tại (> 280 studs)
                    local currentCamp = CombatController.GetBestSubCamp and CombatController.GetBestSubCamp(MonResult.Name, CombatController._fixedAnchorPos)
                    local maxCampLimit = (currentCamp and currentCamp.radius and (currentCamp.radius + 40)) or 280
                    if not inRaidNow and p and (p.Position - anchor).Magnitude > maxCampLimit then
                        anchor = p.Position
                        CombatController._fixedAnchorPos = anchor
                    end
                    local anchorFloorYRaw = CombatController.GetAnchorFloorY and CombatController.GetAnchorFloorY(anchor)
                    local anchorFloorY = (type(anchorFloorYRaw) == "number" and anchorFloorYRaw) or (anchor and anchor.Y) or 0
                    -- [CHỐNG LẶN XUỐNG LÒNG ĐẤT/NƯỚC]: Đảm bảo Player luôn ở trên mặt sàn ít nhất attackHeight studs
                    local minSafePlayerY = 20
                    if (anchor and anchor.Y < -50) or (p and p.Position.Y < -50) then
                        local mobBaseY = (p and p.Position.Y) or (anchor and anchor.Y) or -2160
                        minSafePlayerY = mobBaseY - 50
                    elseif SeaIndex == 1 and (anchor.X > 50000 or (p and p.Position.X > 50000)) then
                        minSafePlayerY = 15
                    end
                    local _safeAnchorFloorY = (type(anchorFloorY) == "number") and anchorFloorY or 0
                    local _mobName = MonResult and MonResult.Name or nil
                    local _mobHeightOverride = _mobName and CombatController.MobAttackHeightOverride and CombatController.MobAttackHeightOverride[_mobName]
                    local _safeAttackHeight = (type(_mobHeightOverride) == "number") and _mobHeightOverride
                        or (type(attackHeight) == "number") and attackHeight
                        or (getgenv()._kaitun_attackHeight or 15)
                    -- Nếu mob có override (ví dụ Vampire) thì ép tuyệt đối hoverY không được vượt quá anchorFloorY + override
                    local hoverY
                    if type(_mobHeightOverride) == "number" then
                        hoverY = _safeAnchorFloorY + _mobHeightOverride -- ép tuyệt đối
                    else
                        hoverY = math.max(_safeAnchorFloorY + _safeAttackHeight, minSafePlayerY)
                    end
                    local targetHoverCF = CFrame.new(anchor.X, hoverY, anchor.Z)
                    local myHrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    -- Điều hướng cổng Mirror Dimension cho Cake Prince / Dough King
                    local _isKataBoss = MonResult and (MonResult.Name == "Cake Prince" or MonResult.Name == "Dough King" or (CombatController.MobNameMatches and (CombatController.MobNameMatches(MonResult.Name, "Cake Prince") or CombatController.MobNameMatches(MonResult.Name, "Dough King"))))
                    if _isKataBoss and myHrp and (myHrp.Position.Y < 3500 and myHrp.Position.Y > -50) and p and (p.Position.Y > 3500 or p.Position.Y < -100) then
                        local gateCF = CFrame.new(-2151.82, 149.32, -12404.9)
                        local dGate = (myHrp.Position - gateCF.Position).Magnitude
                        if dGate > 15 then
                            TweenController.Create(gateCF)
                            task.wait(0.2)
                            continue
                        else
                            pcall(function()
                                local bm = workspace.Map:FindFirstChild("CakeLoaf")
                                bm = bm and bm:FindFirstChild("BigMirror")
                                local mainPart = bm and bm:FindFirstChild("Main")
                                if mainPart and firetouchinterest then
                                    firetouchinterest(myHrp, mainPart, 0)
                                    task.wait(0.1)
                                    firetouchinterest(myHrp, mainPart, 1)
                                end
                            end)
                            task.wait(0.5)
                            continue
                        end
                    end
                    -- [GIỮ VỊ TRÍ ANCHOR ĐỂ GOM QUÁI]: Ưu tiên đứng tại anchor để BringConnV6 gom tất cả quái bãi về dưới chân
                    local mobDistToAnchor = p and (p.Position - anchor).Magnitude or 0
                    local isBossFight = CombatController.IsBoss and (CombatController.IsBoss(MonResult.Name) or CombatController.IsBoss(L))
                    if isBossFight and p then
                        local mobFloorY = (CombatController.GetAnchorFloorY and CombatController.GetAnchorFloorY(p.Position)) or p.Position.Y
                        targetHoverCF = CFrame.new(p.Position.X, math.max(mobFloorY + _safeAttackHeight, minSafePlayerY), p.Position.Z)
                    elseif not inRaidNow and p and myHrp and mobDistToAnchor > 50 then
                        CombatController._mobPullWait = CombatController._mobPullWait or tick()
                        if (tick() - CombatController._mobPullWait) > 4 then
                            local mobFloorY = (CombatController.GetAnchorFloorY and CombatController.GetAnchorFloorY(p.Position)) or p.Position.Y
                            targetHoverCF = CFrame.new(p.Position.X, math.max(mobFloorY + _safeAttackHeight, minSafePlayerY), p.Position.Z)
                        else
                            targetHoverCF = CFrame.new(anchor.X, hoverY, anchor.Z)
                        end
                    else
                        CombatController._mobPullWait = nil
                        targetHoverCF = CFrame.new(anchor.X, hoverY, anchor.Z)
                    end
                    local hoverDist = CaculateDistance(targetHoverCF)
                    if hoverDist > 25 then
                        TweenController.Create(targetHoverCF)
                    else
                        -- Ở cự ly gần trong lúc đánh quái: Giữ vị trí vững vàng bằng GodmaxFloat, KHÔNG gọi TweenService liên tục gây giật/rơi
                        TweenController.HoldPosition(targetHoverCF)
                    end
                    if hoverDist < 150 then
                        y = D and D()
                        if (os.clock() - (_lastCombatGrab or 0)) >= 0.25 then
                            _lastCombatGrab = os.clock()
                            CombatController.Grab(MonResult and MonResult.Name or L or '')
                        end
                        -- [VÔ HIỆU HÓA SERVER HOP RÁC & RESET MOB THEO USER RULE]: Duy trì farm liên tục không ngắt vòng lặp
                        if (FarmFruitMastery or math.huge) - os.time() < 3 and math.floor(MonResult.Humanoid.Health / MonResult.Humanoid.MaxHealth * 100) < 30 and not FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call() then
                            TweenController.Create((p.CFrame) + Vector3.new(0, 25, 0))
                            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Blox Fruit')
                            LockAimPositionTo(MonResult.HumanoidRootPart.CFrame.p)
                            local D = {'Z', 'X', "C", 'V'}
                            local y = D[math.random(1, #D)]
                            SendKey(y, .31)
                        else
                            if not ScriptStorage.ForceToUseSword then
                                local heldTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                                if heldTool and (heldTool.ToolTip == "Melee" or heldTool.Name == "Combat") then
                                    local lvl = heldTool:FindFirstChild("Level")
                                    local beli = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Beli) or (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Beli") and LocalPlayer.Data.Beli.Value) or 0
                                    if heldTool.Name == "Combat" and (ScriptStorage.Melees["Black Leg"] or 0) == 0 and not ScriptStorage.Tools["Black Leg"] and beli >= 150000 and SeaIndex <= 2 then
                                        break -- Thoát attack loop để TasksOrder ưu tiên MeleesController bay đi mua Black Leg ngay!
                                    end
                                    local isBossFight = CombatController.IsBoss and (CombatController.IsBoss(MonResult.Name) or CombatController.IsBoss(L))
                                    if not isBossFight and heldTool.Name == "Combat" and ((ScriptStorage.Melees["Black Leg"] or 0) > 0 or ScriptStorage.Tools["Black Leg"]) then
                                        if ScriptStorage.FarmingMelee and CombatController.EquipMeleeStyle(ScriptStorage.FarmingMelee) then
                                            -- ok
                                        else
                                            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                                        end
                                    elseif not isBossFight and (lvl and lvl.Value >= 400) and ScriptStorage.FarmingMelee and ScriptStorage.Tools[ScriptStorage.FarmingMelee] then
                                        -- Chỉ switch nếu có võ ĐÃ SỞ HỮU khác cần cày (< 400)
                                        if not CombatController.EquipMeleeStyle(ScriptStorage.FarmingMelee) then
                                            break
                                        end
                                    end
                                end
                            end
                            if ScriptStorage.ForceToUseSword then
                                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Sword')
                            else
                                -- Giữ melee đang cầm (không giật sang tool Melee đầu balo nữa);
                                -- tay trống mới trang bị đúng style đang farm
                                local _heldNow = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                                local _heldIsMelee = _heldNow and _heldNow.ToolTip == "Melee" and _heldNow.Name ~= "Combat"
                                if not _heldIsMelee then
                                    if ScriptStorage.FarmingMelee and CombatController.EquipMeleeStyle(ScriptStorage.FarmingMelee) then
                                        -- ok
                                    else
                                        FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                                    end
                                end
                            end
                        end
                        W:Attack(MonResult)
                        if os.time() ~= b then
                            b = os.time()
                            h = h + 1
                            w = w + 1
                        end
                        local _isBoss = CombatController.IsBoss and (CombatController.IsBoss(MonResult.Name) or CombatController.IsBoss(L))
                        if not _isBoss and h > 30 and MonResult.Name ~= "Core" then
                            alert("Take more than 30s to attack, canceling")
                            break
                        end
                    end
                end
            elseif not X then
                local _rk = (CombatController.ResolveMobKey and CombatController.ResolveMobKey(L)) or L
                local h = ScriptStorage.MobRegions[L] or ScriptStorage.MobRegions[_rk]
                if not h then
                    local X = Services.Workspace.Enemies:FindFirstChild(L) or Services.Workspace.Enemies:FindFirstChild(_rk)
                    if not X and CombatController.MobNameMatches then
                        for _, _m in ipairs(Services.Workspace.Enemies:GetChildren()) do
                            if CombatController.MobNameMatches(_m.Name, L) then X = _m break end
                        end
                    end
                    h = X and {X:GetPrimaryPartCFrame().p}
                end
                if not h then
                    local folder = game:GetService("ReplicatedStorage"):FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
                    if folder then
                        local pts = {}
                        for _, ch in pairs(folder:GetChildren()) do
                            if tostring(ch) == tostring(L) or tostring(ch) == tostring(_rk)
                                or (CombatController.MobNameMatches and (CombatController.MobNameMatches(ch.Name, L) or CombatController.MobNameMatches(tostring(ch), L))) then
                                table.insert(pts, ch.CFrame.Position)
                            end
                        end
                        if #pts > 0 then h = pts end
                    end
                end
                if not h then
                    Report('[ Game data error ] Mob with name ' .. tostring(L) .. ' have no spawn region datas')
                    return
                end

                local campCenter = CombatController._fixedAnchorPos or (CombatController.GetDenseCampCenter and CombatController.GetDenseCampCenter(L))
                if not campCenter and h and #h > 0 then
                    local sx, sy, sz = 0, 0, 0
                    for _, pt in ipairs(h) do
                        local pos = typeof(pt) == "CFrame" and pt.Position or pt
                        sx = sx + pos.X; sy = sy + pos.Y; sz = sz + pos.Z
                    end
                    campCenter = Vector3.new(sx / #h, sy / #h, sz / #h)
                end
                if campCenter then CombatController._fixedAnchorPos = campCenter end

                local targetVec = (campCenter + Vector3.new(0, attackHeight, 0))
                local targetCF = CFrame.new(targetVec)
                local distToTarget = CaculateDistance(targetCF)
                
                if _G.ActiveMeleeQuest or CombatController._abortCombat then
                    CombatController._abortCombat = nil
                    if TweenController and TweenController.StopMovement then
                        TweenController.StopMovement()
                    end
                    return
                end

                if distToTarget > 8 then
                    if not CombatController._lastTweenTarget
                        or (CombatController._lastTweenTarget - targetVec).Magnitude > 5
                        or (os.clock() - (CombatController._lastTweenTime or 0)) > 3 then
                        TweenController.Create(targetCF)
                        CombatController._lastTweenTarget = targetVec
                        CombatController._lastTweenTime = os.clock()
                    end
                else
                    -- [CHUẨN IN-CAMP HOVER]: Đứng im lơ lửng tại mỏ neo bãi chờ quái respawn, TUYỆT ĐỐI KHÔNG TUẦN TRA ĐỔI ĐIỂM
                    TweenController.HoldPosition(targetCF)
                    local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        hrp.CFrame = targetCF
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end
        end
    end
    LevelFarmTTL = 0
    LastTravel = os.time()
    FunctionsHandler = {Initalized = false}
    getgenv().FunctionsHandler = FunctionsHandler
    setmetatable(FunctionsHandler, {__index = function(h, X)
        QueryResult = rawget(h, X)
        if not QueryResult then
            return {
                Register = function(w)
                    if w == false then return end
                    Result = {CacheListener = {}, RealCache = {}, Methods = {}, Constants = {}, Events = {}, Initalized = true}
                    function Result.RegisterMethod(w, D, y)
                        w.Methods[D] = {Name = D, Callback = y, Call = function(w, ...) return w.Callback(...) end, Events = {}}
                        return true
                    end
                    setmetatable(Result.Constants, {__newindex = function() assert(false, 'cannot change constant value!') end})
                    if h.Constants[Key] then
                        function Result.SaveConstant(w, w, w) return assert(false, 'constant name was used before!') end
                        rawset(h.Constants, Key, Value)
                    end
                    function Result.Set(h, w, D)
                        h.CacheListener[w] = D
                        return D
                    end
                    function Result.Get(h, w) return h.Constants[w] or h.RealCache[w] end
                    function Result.AddVariableChangeListener(h, w, D) h.Events[w] = D end
                    Result.CacheListener.__parent = Result
                    setmetatable(Result.CacheListener, {__newindex = function(h, w, D)
                        _ = h.__parent.Events[w] and h.__parent.Events[w](w, D)
                        h.__parent.RealCache[w] = D
                    end})
                    FunctionsHandler[X] = Result
                end, Initalized = false
            }
        end
        return QueryResult
    end})
    function FunctionsHandler.SynchorizeUntilModuleLoaded(h, X)
        local w = os.time()
        while not h.Initalized do
            task.wait()
            local h = os.time() - w
            assert(not (X and h > X), "timed out")
        end
    end
    function GetCurrentClaimQuest(h)
        return ParseCurrentQuest()
    end
    FunctionsHandler.PullLever:Register()
    FunctionsHandler.MirrorAndValk:Register()
    FunctionsHandler.LocalPlayerController.Register()
    FunctionsHandler.ExpRedeem:Register()
    FunctionsHandler.FactoryController:Register()
    FunctionsHandler.LevelFarm:Register()
    FunctionsHandler.Saber:Register()
    FunctionsHandler.Rengoku:Register()
    FunctionsHandler.Yama:Register()
    FunctionsHandler.Tushita:Register()
    FunctionsHandler.Pole:Register()
    FunctionsHandler.FoxLamp:Register()
    FunctionsHandler.DarkDagger:Register()
    FunctionsHandler.Canvander:Register()
    FunctionsHandler.BuddySword:Register()
    FunctionsHandler.HallowScythe:Register()
    FunctionsHandler.CursedDualKatana:Register()
    FunctionsHandler.AcidumRifle:Register()
    FunctionsHandler.Kabucha:Register()
    FunctionsHandler.VenomBow:Register()
    FunctionsHandler.SoulGuitar:Register()
    FunctionsHandler.DragonStorm:Register()
    FunctionsHandler.InsictV2:Register()
    FunctionsHandler.RainbowSaviour:Register()
    FunctionsHandler.DarkBladeV2:Register()
    FunctionsHandler.SecondSeaPuzzle:Register()
    FunctionsHandler.ColosseumPuzzle:Register()
    FunctionsHandler.Trevor:Register()
    FunctionsHandler.EvoRace:Register() 
    FunctionsHandler.Wenlocktoad:Register()
    FunctionsHandler.DarkBladeV3:Register()
    FunctionsHandler.ThirdSeaPuzzle:Register()
    FunctionsHandler.DojoQuest:Register()
    FunctionsHandler.RaceAwakening:Register()
    FunctionsHandler.PirateRaid:Register()
    FunctionsHandler.RaidController:Register()
    FunctionsHandler.MeleesController:Register()
    FunctionsHandler.KataFragTask:Register()
    FunctionsHandler.Superhuman:Register()
    FunctionsHandler.DeathStep:Register()
    FunctionsHandler.SharkmanKarate:Register()
    FunctionsHandler.ElectricClaw:Register()
    FunctionsHandler.DragonTalon:Register()
    FunctionsHandler.Godhuman:Register()
    FunctionsHandler.BossesTask:Register()
    FunctionsHandler.SpecialBossesTask:Register()
    FunctionsHandler.CollectDrops:Register()
    FunctionsHandler.CollectBerries:Register()
    FunctionsHandler.UtillyItemsActivitation:Register()
    local FruitValues = {
        ["Rocket"] = 5000, ["Spin"] = 7500, ["Chop"] = 30000, ["Spring"] = 60000, ["Bomb"] = 80000,
        ["Smoke"] = 100000, ["Spike"] = 180000, ["Flame"] = 250000, ["Falcon"] = 300000,
        ["Ice"] = 350000, ["Sand"] = 420000, ["Dark"] = 500000, ["Diamond"] = 600000,
        ["Light"] = 650000, ["Rubber"] = 750000, ["Barrier"] = 800000, ["Ghost"] = 940000, ["Magma"] = 850000,
        ["Quake"] = 1000000, ["Buddha"] = 1200000, ["Love"] = 1300000, ["Spider"] = 1500000,
        ["Sound"] = 1700000, ["Phoenix"] = 1800000, ["Portal"] = 1900000, ["Rumble"] = 2100000,
        ["Pain"] = 2300000, ["Blizzard"] = 2400000, ["Gravity"] = 2500000, ["Mammoth"] = 2700000,
        ["T-Rex"] = 2700000, ["Dough"] = 2800000, ["Shadow"] = 2900000, ["Venom"] = 3000000,
        ["Control"] = 3200000, ["Spirit"] = 3400000, ["Dragon"] = 3500000, ["Leopard"] = 5000000,
        ["Kitsune"] = 8000000
    }
    
    local MythicFruits = {
        "Gravity", "Mammoth", "T-Rex", "Dough", "Shadow", "Venom", "Control", "Spirit", "Dragon", "Leopard", "Kitsune",
        "Gas", "Yeti", "Tiger", "Creation"
    }
    
    -- Kiểm tra kho: Đủ 5 trái thường (< 1M) để mua 5 chip raid và 1 trái > 1M (non-mythic) nộp Trevor
    function CheckFruitRequirements()
        local over1M = 0
        local trash = 0
        local LP = game.Players.LocalPlayer

        -- 1. Quét chuẩn xác từ UserCache của ItemReplicationService (PhysicalMoveset = Trái Ác Quỷ lưu trong rương)
        pcall(function()
            local IRS = require(game.ReplicatedStorage.ItemReplicationService)
            local userCache = IRS._UserCache and IRS._UserCache[LP.UserId]
            if userCache then
                local Q = userCache:GetItems("Quantity")
                local C = require(game.ReplicatedStorage.ItemConfig)
                for _, v in pairs(Q or {}) do
                    pcall(function()
                        local c = C.match(v.ItemId):unwrap()
                        if c and c.Index and c.Index.IdType == "PhysicalMoveset" then
                            local clean = c.Index.DebugLabel:gsub("%s*%[.-%]%s*$", "")
                            for fName, fVal in pairs(FruitValues) do
                                if string.find(clean, fName) then
                                    local isMythic = false
                                    for _, m in ipairs(MythicFruits) do
                                        if m == fName or string.find(clean, m) then isMythic = true; break end
                                    end
                                    local count = v.Value or 1
                                    if fVal >= 1000000 and not isMythic then
                                        over1M = over1M + count
                                    elseif fVal < 1000000 and not isMythic then
                                        trash = trash + count
                                    end
                                    break
                                end
                            end
                        end
                    end)
                end
            end
        end)

        return (over1M >= 1), (trash >= 5)
    end
 
    local function HasLightningBolt()
        local lp = game.Players.LocalPlayer
        if lp then
            local bp = lp:FindFirstChild("Backpack")
            local char = lp.Character
            if (bp and bp:FindFirstChild("Lightning Bolt")) or (char and char:FindFirstChild("Lightning Bolt")) then
                return true
            end
            if (bp and bp:FindFirstChild("Electro")) or (char and char:FindFirstChild("Electro")) then
                return true
            end
        end
        if ScriptStorage.Melees and (ScriptStorage.Melees["Electro"] or 0) > 0 then
            return true
        end
        if ScriptStorage.Tools and (ScriptStorage.Tools["Electro"] or ScriptStorage.Tools["Lightning Bolt"]) then
            return true
        end
        if ScriptStorage.Backpack and ScriptStorage.Backpack["Lightning Bolt"] then
            local item = ScriptStorage.Backpack["Lightning Bolt"]
            local count = type(item) == "table" and (item.Count or item.count or 0)
                or (type(item) == "number" and item or 0)
            if count >= 1 then return true end
        end
        local foundInCache = false
        pcall(function()
            local IRS = game:GetService("ReplicatedStorage"):FindFirstChild("ItemReplicationService")
            if IRS and IRS._UserCache and IRS._UserCache[lp.UserId] then
                for _, it in pairs(IRS._UserCache[lp.UserId]) do
                    if type(it) == "table" and (it.Name == "Lightning Bolt" or it.id == "Lightning Bolt") then
                        local count = it.Count or it.count or 1
                        if count >= 1 then
                            foundInCache = true
                            break
                        end
                    end
                end
            end
        end)
        if foundInCache then return true end
        return false
    end

    local _AllBloxPromoCodes = {
        "SUB2GAMERROBOT_EXP1", "Sub2CaptainMaui", "Sub2Fer999", "Enyu_is_Pro",
        "Magicbus", "JCWK", "Starcodeheo", "Bluxxy", "kittgaming", "Axiore",
        "Sub2Daigrock", "Sub2NoobMaster123", "Sub2OfficialNoobie", "StrawHatMaine",
        "TheGreatAce", "TantaiGaming", "EASTEREXP", "KITT_RESET", "SUB2GAMERROBOT_RESET1",
        "Sub2UncleKizaru", "Bignews", "Fudd10", "fudd10_v2", "Chandler"
    }

    local _ExpRedeemRunning = false
    local _ExpRedeemedDone = false

    FunctionsHandler.ExpRedeem:RegisterMethod("Refresh", function()
        if _ExpRedeemedDone or _ExpRedeemRunning then return false end
        return true
    end)

    FunctionsHandler.ExpRedeem:RegisterMethod("Start", function()
        if _ExpRedeemedDone or _ExpRedeemRunning then return end
        _ExpRedeemRunning = true
        task.spawn(function()
            local rs = game:GetService("ReplicatedStorage")
            local remotes = rs:WaitForChild("Remotes", 15)
            local redeemRemote = remotes and remotes:WaitForChild("Redeem", 15)
            if not redeemRemote then
                _ExpRedeemRunning = false
                return
            end
            local successCount = 0
            for _, code in ipairs(_AllBloxPromoCodes) do
                pcall(function()
                    local res = redeemRemote:InvokeServer(code)
                    if res and res ~= "" then
                        print("[Redeem Code] " .. code .. " -> " .. tostring(res))
                        if tostring(res):find("SUCCESS") then
                            successCount = successCount + 1
                        end
                    end
                end)
                task.wait(0.25)
            end
            _ExpRedeemedDone = true
            _ExpRedeemRunning = false
            alert("[ Promo Codes ]", "Da xu ly xong tat ca Promo Codes! (Active 2x EXP & Stat Resets)")
            print("[Blox Fruits] All promo codes processed!")
        end)
    end)

    FunctionsHandler.LevelFarm:RegisterMethod("Refresh", function()
        if IsInRaid and IsInRaid() then return false end
        local h = game.Players.LocalPlayer.Data.Level.Value
        if SeaIndex == 1 and h >= 700 and not FunctionsHandler.SecondSeaPuzzle:Get('IsCompleted') then
            return false
        end
        if SeaIndex == 1 and not HasLightningBolt() then
            return "LightningBolt"
        end
        if h < 75 then return 1
        else return 4 end
        return true
    end)
    -- FarmLevel-only ping guard: three consecutive >200 ms readings by default.
    function KaitunFarmPingStep(state,ping,now,threshold,samples,interval)
        if now<(state.nextAt or 0) then return false end
        state.nextAt=now+interval
        if state.lastAt and now-state.lastAt>interval*3 then state.high=0 end
        state.lastAt=now
        if type(ping)~="number" or ping~=ping or ping==math.huge or ping<=0 then state.high=0;return false end
        state.ping=ping
        state.high=ping>threshold and ((state.high or 0)+1) or 0
        return state.high>=samples
    end
    function KaitunCheckFarmPing()
        if Config.HopLowPing ~= true then
            local state = getgenv().KaitunFarmPingState
            if state then
                state.high = 0
                state.nextAt = 0
                state.pendingUntil = nil
            end
            return false
        end
        local options=type(Config.PingHop)=="table" and Config.PingHop or {}
        local now=os.clock()
        local env=getgenv()
        local state=env.KaitunFarmPingState
        if not state or state.job~=game.JobId then
            state={job=game.JobId,joinedAt=now,high=0,nextAt=0,lastHop=-math.huge}
            env.KaitunFarmPingState=state
        end
        if now<(state.pendingUntil or 0) then return true end
        if _G.Stop or _G.ActiveMeleeQuest or (IsInRaid and IsInRaid()) then state.high=0;return false end
        if now-state.joinedAt<math.max(0,tonumber(options.JoinGrace) or 30)
            or now-state.lastHop<math.max(15,tonumber(options.Cooldown) or 120) then return false end
        if now<(state.nextAt or 0) then return false end
        local ok,ping=pcall(function()
            return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        local threshold=math.max(1,tonumber(options.Threshold) or 200)
        local samples=math.max(1,math.floor(tonumber(options.Samples) or 3))
        local interval=math.max(1,tonumber(options.Interval) or 2)
        if not KaitunFarmPingStep(state,ok and tonumber(ping) or nil,now,threshold,samples,interval) then return false end
        state.high=0;state.lastHop=now;state.pendingUntil=now+15
        SetTask("MainTask",string.format("Farm Level | Ping %.0f > %.0f ms - hopping",state.ping,threshold))
        if CombatController then CombatController._abortCombat=true end
        if TweenController and TweenController.StopMovement then TweenController.StopMovement() end
        task.spawn(function()
            local hopOK,hopError=pcall(function() Hop.A(8) end)
            if not hopOK then
                state.pendingUntil=0
                warn("[KaitunBF PingHop] Hop request failed: "..tostring(hopError))
            end
        end)
        return true
    end
    -- Farm-level presence is sent by the existing loader heartbeat only.
    function KaitunFarmServerStep(active)
        local env=getgenv()
        local enabled=active and Config["Block Account"]~=false and not _G.Stop
            and not _G.ActiveMeleeQuest and not (IsInRaid and IsInRaid())
        local presence=env.KaitunFarmPresence
        if not presence then presence={};env.KaitunFarmPresence=presence end
        presence.active=enabled==true
        presence.accountId=tostring(game.Players.LocalPlayer.UserId)
        presence.jobId=tostring(game.JobId)
        presence.touchedAt=os.clock()
        if not enabled then return false end
        local runtime=env.KurinianRuntime
        local decision=type(runtime)=="table" and runtime.farmLevelDecision
        local now=os.clock()
        local state=env.KaitunFarmServerState
        if not state or state.job~=game.JobId then
            state={job=game.JobId,attempts=0,nextAt=0,pendingUntil=0}
            env.KaitunFarmServerState=state
        end
        if now<state.pendingUntil then return true end
        if not runtime or now-(runtime.farmLevelDecisionAt or -1000)>12 then return false end
        if type(decision)~="table" or decision.hop~=true
            or decision.jobId~=presence.jobId or decision.accountId~=presence.accountId then return false end
        if now<state.nextAt then return false end
        env.KaitunSameKeyHopAttempts=math.min(9,(tonumber(env.KaitunSameKeyHopAttempts) or 0)+1)
        state.attempts=env.KaitunSameKeyHopAttempts
        local delay=math.min(60,15+state.attempts*5)
        local blocked=env.KaitunSameKeyBlockedServers or {}
        env.KaitunSameKeyBlockedServers=blocked
        for job,expiry in pairs(blocked) do if expiry<=os.time() then blocked[job]=nil end end
        blocked[tostring(game.JobId)]=os.time()+300
        state.nextAt=now+delay
        state.pendingUntil=now+10
        SetTask("MainTask","Farm Level | Same-key account in this server - hopping")
        if CombatController then CombatController._abortCombat=true end
        if TweenController and TweenController.StopMovement then TweenController.StopMovement() end
        task.spawn(function()
            if not presence.active or env.KaitunFarmPresence~=presence then return end
            Config._FarmLevelHopActive=true
            local ok,err=pcall(function() Hop.A(8) end)
            Config._FarmLevelHopActive=nil
            if not ok then warn("[KaitunBF SameKey] "..tostring(err)) end
        end)
        return true
    end
    local function KaitunRunFarmLevel(h)
        if IsInRaid and IsInRaid() then return end
        if _G.ActiveMeleeQuest then return end
        if CombatController then CombatController._abortCombat = nil end
        if SeaIndex == 3 then
            local hasGodhuman = ScriptStorage.Tools['Godhuman'] or (ScriptStorage.Melees and (ScriptStorage.Melees['Godhuman'] or 0) > 0)
            if not hasGodhuman then
                local electroMas = (GetTrueMastery and GetTrueMastery("Electro")) or 0
                local hasElectricClaw = ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees and (ScriptStorage.Melees['Electric Claw'] or 0) > 0)
                local lp = game.Players.LocalPlayer
                local liveBeli = (lp and lp:FindFirstChild("Data") and lp.Data:FindFirstChild("Beli") and lp.Data.Beli.Value) or (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Beli) or 0
                local liveFrags = (lp and lp:FindFirstChild("Data") and lp.Data:FindFirstChild("Fragments") and lp.Data.Fragments.Value) or (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Fragments) or 0
                if electroMas >= 400 and liveBeli >= 3000000 and liveFrags >= 5000 and not hasElectricClaw then
                    if J and J.AbandonQuest then pcall(J.AbandonQuest) end
                    return
                end
                local fishmanMas = (GetTrueMastery and GetTrueMastery("Fishman Karate")) or 0
                local hasSharkman = ScriptStorage.Tools['Sharkman Karate'] or (ScriptStorage.Melees and (ScriptStorage.Melees['Sharkman Karate'] or 0) > 0)
                if fishmanMas >= 400 and liveBeli >= 2500000 and liveFrags >= 5000 and not hasSharkman then
                    if J and J.AbandonQuest then pcall(J.AbandonQuest) end
                    return
                end
            end
        end
        if h == "LightningBolt" then
            SetTask("MainTask", "Farm Lightning Bolt | Ưu tiên Level 1")
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")

            local CS = game:GetService("CollectionService")
            local function findLitCloud()
                local sky =  (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Sky"))
                local cloudPieces = workspace:FindFirstChild("CloudPieces")
                local best, bestScore = nil, nil

                for _, part in ipairs(CS:GetTagged("M1HitRegistry")) do
                    if part:IsA("BasePart") and part:IsDescendantOf(workspace)
                        and string.find(string.lower(part.Name), "cloud", 1, true)
                        and ((sky and part:IsDescendantOf(sky)) or (cloudPieces and part:IsDescendantOf(cloudPieces)) or part.Position.Y > 500) then
                        local s = part.Color.R + part.Color.G + part.Color.B
                        if s < 2.88 and (not best or s < bestScore) then
                            best, bestScore = part, s
                        end
                    end
                end

                if not best and cloudPieces then
                    for _, part in ipairs(cloudPieces:GetDescendants()) do
                        if part:IsA("BasePart") and string.find(string.lower(part.Name), "cloud", 1, true) then
                            local s = part.Color.R + part.Color.G + part.Color.B
                            if s < 2.88 and (not best or s < bestScore) then
                                best, bestScore = part, s
                            end
                        end
                    end
                end
                return best
            end

            local function hitLitCloud(cloud)
                if not cloud or not cloud.Parent then return false end
                local char = LP.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not root or not hum or hum.Health <= 0 then return false end

                local tool = char:FindFirstChildOfClass("Tool")
                if not tool then
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                    tool = char:FindFirstChildOfClass("Tool")
                end

                pcall(function()
                    local Net = game:GetService("ReplicatedStorage"):FindFirstChild("Modules") and game:GetService("ReplicatedStorage").Modules:FindFirstChild("Net")
                    if Net then
                        local m = require(Net)
                        local RegAtk = m:RemoteEvent("RegisterAttack", true)
                        local RegHit = m:RemoteEvent("RegisterHit", true)
                        if RegAtk then RegAtk:FireServer(0.4) end
                        if RegHit then RegHit:FireServer(cloud) end
                    end
                end)
                return true
            end

            local _noCloudSince = tick()
            local _lastInvRefresh = tick()

            while SeaIndex == 1 and not HasLightningBolt() do
                local cloud = findLitCloud()
                if not cloud or not cloud.Parent then
                    SetTask("SubTask", "Waiting for a charged cloud (Sky Island)")
								TweenController.Create(CFrame.new(-4953.20703125, 295.74420166015625, -2899.22900390625))

                    if tick() - _noCloudSince > 35 then
                        SetTask("MainTask", "Farm Lightning Bolt | Server không có cloud, đang đổi server...")
                        if Hop and Hop.A then
                            Hop.A()
                        elseif Lowhop then
                            Lowhop()
                        end
                        task.wait(5)
                        return
                    end
                    task.wait(1)
                else
                    _noCloudSince = tick()
                    SetTask("SubTask", "Found charged cloud! Attacking...")
                    local hover = cloud.CFrame + Vector3.new(0, math.min(cloud.Size.Y / 2 + 5, 90), 0)
                    TweenController.Create(hover)
                    if CaculateDistance(hover) < 15 then
                        SetTask("MainTask", "Farm Lightning Bolt | Đang đánh charged cloud...")
                        hitLitCloud(cloud)
                    end
                    task.wait(0.25)
                end

                if tick() - _lastInvRefresh >= 2 then
                    _lastInvRefresh = tick()
                    pcall(RefreshInventory)
                    if HasLightningBolt() then break end
                end
            end
            return
        end

    local function GetMaterialCount(matName)
        if not matName then return 0 end
        local count = 0
        pcall(function()
            local RS = game:GetService("ReplicatedStorage")
            local repModule = require(RS.ItemReplicationService)
            local itemConfig = require(RS.ItemConfig)
            local cache = repModule._UserCache and repModule._UserCache[game.Players.LocalPlayer.UserId]
            if cache then
                local qItems = cache:GetItems("Quantity") or {}
                for _, item in pairs(qItems) do
                    local matchOk, data = pcall(function() return itemConfig.match(item.ItemId):unwrap() end)
                    local label = matchOk and data and data.Index and data.Index.DebugLabel
                    if label and label:lower():find(matName:lower(), 1, true) then
                        count = tonumber(item.Value) or 0
                        return
                    end
                end
            end
        end)
        if count > 0 then return count end
        if ScriptStorage.Backpack and ScriptStorage.Backpack[matName] then
            return tonumber(ScriptStorage.Backpack[matName].Count) or 0
        end
        return 0
    end

        if SeaIndex == 3 then
            local bonesCount = GetMaterialCount("Bones")
            if bonesCount >= 50 and os.time() > (BonesCooldown or 0) then
                pcall(function()
                    local s1, s2, s3, w = Remotes.CommF_:InvokeServer("Bones", 'Check')
                    local serverBones = tonumber(s1) or 0
                    if serverBones >= 50 then
                        Remotes.CommF_:InvokeServer('Bones', 'Buy', 1, 1)
                        task.wait(0.5)
                        RefreshInventory()
                    else
                        BonesCooldown = os.time() + 60
                    end
                end)
            end
        end
        local X = ScriptStorage.PlayerData.Level
        if GodHumanFlag then
            local w, D = (function()
                getgenv()["   mphm ><<3"] = {}
                for y, L in GodhumanMaterials do
                    local curCnt = GetMaterialCount(y)
                    if curCnt < L[1] then
                        getgenv()['   mphm >< <3'] = {y, L}
                        break
                    end
                end
                return unpack(getgenv()["   mphm >< <3"] or {})
            end)()
            if w then
                if SeaIndex ~= D[2] then
                    alert('Material - ' .. w, "Travelling sea " .. D[2])
                    Remotes.CommF_:InvokeServer("Travel" .. SeaIndexes[D[2]])
                    return
                end
                SetTask("MainTask", "Material Farming | Godhuman | " .. w .. " | In Progress")
                if X >= D[4][3] then
                    local w, y = GetCurrentClaimQuest()
                    if w then
                        CombatController.Attack(D[3]); return 
                    else
                        local w = ScriptStorage.NPCs[D[4][4]]
                        w = w and w:GetModelCFrame()
                        if w then
                            TweenController.Create(w + Vector3.new(0, 5, 3))
                            if CaculateDistance(w) < 10 then task.wait(1)
                            else return end
                        else
                            Report("NPC HauntedQuest2 not found")
                        end
                        J.StartQuest(D[4][1], D[4][2])
                        return
                    end
                end
                CombatController.Attack(D[3])
                return
            end
            local curFrags = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Fragments) or 0
            local curBeli = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Beli) or 0
            if curFrags >= 5000 and curBeli >= 5000000 then
                Remotes.CommF_:InvokeServer("BuyGodhuman", true)
                Remotes.CommF_:InvokeServer("BuyGodhuman")
            end
            GodHumanFlag = false
            return true
        end
        -- [Bones farming disabled: prioritize straight level farming to Level 2800]
        --[[
        if X >= 2025 and X < MaxLevel and (ScriptStorage.Backpack.Bones or {Count = 0}).Count < 500 then
            SetTask('MainTask', "Farming  Bones ")
            CurrentClaimQuest3 = GetCurrentClaimQuest(true)
            if CurrentClaimQuest3 then
                if not string.find(CurrentClaimQuest3, 'Demonic') then J.AbandonQuest(); return
                else 
                    CombatController.Attack({'Reborn Skeleton', "Living Zombie", "Demonic Soul", 'Posessed Mummy'}); 
                    return 
                end
            else
                print("StartQuest", CurrentClaimQuest3)
                local X = ScriptStorage.NPCs["Haunted Castle Quest Giver 2"]
                X = X and X:GetModelCFrame()
                if X then
                    TweenController.Create(X + Vector3.new(0, 5, 3))
                    if CaculateDistance(X) < 20 then task.wait(1)
                    else return end
                else
                    Report("NPC HauntedQuest2 not found")
                end
                J.StartQuest('HauntedQuest2', 1)
                return
            end
        end
        --]]
        if os.time() - LastTravel > 60 then
            if X >= 1500 and SeaIndex == 2 then
                local hasDragonClaw = ScriptStorage.Tools['Dragon Claw'] or (ScriptStorage.Melees['Dragon Claw'] or 0) > 0
                local dragonClawMas = (GetTrueMastery and GetTrueMastery("Dragon Claw")) or 0
                local curBeli = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Beli) or 0
                local curFrags = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Fragments) or 0
                local needBuySuperhuman = Config and Config.Items and Config.Items.GodHuman and not GodHumanFlag
                    and not (ScriptStorage.Tools['Superhuman'] or (ScriptStorage.Melees['Superhuman'] or 0) > 0)
                    and curBeli >= 3000000
                    and GetTrueMastery("Black Leg") >= 300 and GetTrueMastery("Electro") >= 300
                    and GetTrueMastery("Fishman Karate") >= 300 and dragonClawMas >= 300
                local needBuyDeathStep = Config and Config.Items and Config.Items.GodHuman and not GodHumanFlag
                    and not (ScriptStorage.Tools['Death Step'] or (ScriptStorage.Melees['Death Step'] or 0) > 0)
                    and curBeli >= 2500000 and curFrags >= 5000 and GetTrueMastery("Black Leg") >= 400
                local needBuySharkman = Config and Config.Items and Config.Items.GodHuman
                    and not (ScriptStorage.Tools['Sharkman Karate'] or (ScriptStorage.Melees['Sharkman Karate'] or 0) > 0)
                    and curBeli >= 2500000 and curFrags >= 5000 and GetTrueMastery("Fishman Karate") >= 400
                if _G.ActiveMeleeQuest or not hasDragonClaw or dragonClawMas < 400 or needBuySuperhuman or needBuyDeathStep or needBuySharkman then
                    -- Đang ở Sea 2 để mua võ (Dragon Claw / Superhuman / Death Step / Sharkman) -> Không tự động quay lại Sea 3!
                else
                    local doorBlocked = false
                    pcall(function()
                        local door = Services.Workspace.Map.IceCastle.Hall.LibraryDoor
                        if door and door:FindFirstChild('PhoeyuDoor') then doorBlocked = true end
                    end)
                    if not doorBlocked then
                        SetTask('MainTask', 'Sea Travel | Teleporting to Third Sea')
                        Remotes.CommF_:InvokeServer("TravelZou")
                        LastTravel = os.time()
                    end
                end
            elseif X >= 700 and SeaIndex == 1 then
                SetTask('MainTask', 'Sea Travel | Teleporting to Second Sea')
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
                task.wait(1)
                Remotes.CommF_:InvokeServer("TravelDressrosa")
                LastTravel = os.time()
            end
        end
        -- [BỎ SĂN BOSS NGOÀI LỀ / DOUGH KING / SERPENT HUNTER - TẬP TRUNG FARM LEVEL]
        if h == 1 then
            SetTask('MainTask', 'Farm Level : Attack Sky Bandit')
            CombatController.Attack("Sky Bandit")
        else
            local questData = GetTripleQuest()  
            local mobName   = (type(h) == "string" and h ~= "LightningBolt" and h ~= "" and h) or questData.NameMonster
            local questId   = questData.NameQuest
            local questIdx  = questData.ID

            if not mobName or not questId then
                J:RefreshQuest()
                return
            end
            -- [DOUBLE-CHECK ANTI-OVERWRITE LOCK]
            local curQMob, curQTitle, curQProg, curQMax = ParseCurrentQuest()
            CurrentClaimQuest1 = curQMob or GetCurrentClaimQuest()
            if ScriptStorage.PlayerData.Level == MaxLevel then return end
            
            -- Nếu quest đã có tiến trình (ví dụ 4/8), TUYỆT ĐỐI KHÔNG nhận lại quest mới!
            local hasProgress = (curQProg and curQProg > 0)
            local function _normQ(s)
                return string.lower(tostring(s or "")):gsub("%s+", ""):gsub("^mil%.?", "military"):gsub("s$", "")
            end
            local isMatchingQuest = CurrentClaimQuest1 and (
                CurrentClaimQuest1 == mobName 
                or CurrentClaimQuest1 == (mobName .. "s") 
                or mobName:find(CurrentClaimQuest1, 1, true) 
                or CurrentClaimQuest1:find(mobName, 1, true) 
                or _normQ(CurrentClaimQuest1) == _normQ(mobName)
                or (CombatController and CombatController.MobNameMatches and CombatController.MobNameMatches(CurrentClaimQuest1, mobName))
            )

            if CurrentClaimQuest1 or hasProgress then
                if not isMatchingQuest and not hasProgress then
                    -- Quest UI co the chua load kip sau khi nhan -> doi mismatch 3 tick lien tiep
                    -- moi huy (chong huy oan quest vua nhan nhu Military Soldier)
                    getgenv().KaitunMismatchCount = getgenv().KaitunMismatchCount or {}
                    local mm = getgenv().KaitunMismatchCount
                    local mkey = tostring(CurrentClaimQuest1) .. ">" .. tostring(mobName)
                    if mm.last ~= mkey then mm.last, mm.count = mkey, 1 else mm.count = (mm.count or 0) + 1 end
                    if (mm.count or 0) >= 3 then
                        mm.last, mm.count = nil, 0
                        SetTask("MainTask", "huy quest")
                        J.AbandonQuest()
                    end
                    return
                end
                getgenv().KaitunMismatchCount = nil
                local targetMob = (hasProgress and CurrentClaimQuest1) or mobName
                SetTask("MainTask", " Farm Level : " .. targetMob .. " (" .. tostring(curQProg or 0) .. "/" .. tostring(curQMax or 8) .. ")")
                local t = os.time()
                CombatController.Attack(targetMob)
                LevelFarmTTL = LevelFarmTTL + os.time() - t
            else
                local retryMob = ParseCurrentQuest()
                if retryMob then
                    return -- Quest vừa load xong, đợi nhịp sau
                end
                -- Prisoner + Dangerous Prisoner: tween toi NPC quest roi moi nhan (khong bypass)
                if (mobName == "Dangerous Prisoner" or mobName == "Prisoner") and SeaIndex == 1 then
                    local dpNPC = CFrame.new(5309.6474609375, 1.654262661933899, 477.8815612792969)
                    if CaculateDistance(dpNPC) > 10 then
                        TweenController.Create(dpNPC)
                        return
                    end
                end
                LevelFarmTTL = 0
                J.StartQuest(questId, questIdx)
                task.wait(0.3)
                local t = os.time()
                CombatController.Attack(mobName)
                LevelFarmTTL = LevelFarmTTL + os.time() - t
            end
end
    end
    FunctionsHandler.LevelFarm:RegisterMethod("Start",function(h)
        if KaitunFarmServerStep(true) or KaitunCheckFarmPing() then
            KaitunFarmServerStep(false)
            return
        end
        local active=true
        task.spawn(function()
            while active do
                task.wait(1)
                if active and (KaitunFarmServerStep(true) or KaitunCheckFarmPing()) then break end
            end
        end)
        local results=table.pack(xpcall(function() return KaitunRunFarmLevel(h) end,function(err)
            return debug.traceback(tostring(err),2)
        end))
        active=false
        KaitunFarmServerStep(false)
        if not results[1] then error(results[2],0) end
        return table.unpack(results,2,results.n)
    end)
    FunctionsHandler.LocalPlayerController:RegisterMethod("EquipTool", function(h)
        if not Humanoid then return end
        for _, X in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if X:IsA('Tool') and X.Name ~= "Tool" and (X.Name == tostring(h) or (X.ToolTip == h and X.Name ~= "Combat")) then
                LocalPlayer.Character:WaitForChild('Humanoid'):EquipTool(X)
                return
            end
        end
        for _, X in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if X:IsA('Tool') and X.Name ~= "Tool" and (X.Name == tostring(h) or X.ToolTip == h) then
                LocalPlayer.Character:WaitForChild('Humanoid'):EquipTool(X)
                return
            end
        end
    end)
    FunctionsHandler.LocalPlayerController:RegisterMethod('ToggleAbilities', function(h, X)
        if h == 'Buso' then
            if LocalPlayer:HasTag('Buso') and not X or X then Remotes.CommF_:InvokeServer('Buso') end
        elseif h == "Observation" then
        end
    end)
    FunctionsHandler.LocalPlayerController:RegisterMethod('SetupAbilitiesToggle', function()
        FunctionsHandler.LocalPlayerController.Methods.ToggleAbilities:Call('Buso', true)
        FunctionsHandler.LocalPlayerController.Methods.ToggleAbilities:Call('Observation', true)
    end)
        FunctionsHandler.Saber:RegisterMethod('Refresh', function()
        if not Config.Saber then return end
        local h
        if ScriptStorage.Backpack.Saber then return end
        if ScriptStorage.PlayerData.Level < 200 then return end
        local X = Remotes.CommF_:InvokeServer('ProQuestProgress')
        for w, w in X.Plates do if w == false then h = 1 end end
        if not h then
            if not X.UsedTorch then h = 2
            elseif not X.UsedCup then h = 3
            elseif not X.TalkedSon then h = 4
            elseif not X.KilledMob then h = 5
            elseif not X.UsedRelic then h = 6
            elseif not X.KilledShanks and ScriptStorage.Enemies["Saber Expert"] then h = 7 end
        end
        FunctionsHandler.Saber:Set("CurrentProgressLevel", h)
        FunctionsHandler.Saber:Set('LastestRefreshSenque', os.time())
        return h
    end)

    FunctionsHandler.Saber:RegisterMethod('GetQuestplates', function()
        local h = FunctionsHandler.Saber:Get("QuestplatesCache")
        if h then return h end
        local h = Services.Workspace.Map.Jungle
        local X = {}
        table.foreach(h.QuestPlates:GetChildren(), function(h, w) h = w:FindFirstChild("Button") and table.insert(X, w) end)
        FunctionsHandler.Saber:Get('QuestplatesCache', X)
        return X
    end)
    FunctionsHandler.Saber:RegisterMethod('Start', function()
        local h, X = FunctionsHandler.Saber:Get("CurrentProgressLevel"), FunctionsHandler.Saber:Get('LastestRefreshSenque')
        print("[ Debug ] Saber quest indexes", h)
        if not h then
            FunctionsHandler.Saber.Methods.Refresh:Call()
            return FunctionsHandler.Saber.Methods.Start:Call()
        elseif h == 0 then
        elseif os.time() - X > 60 then
            FunctionsHandler.Saber.Methods.Refresh:Call()
            return FunctionsHandler.Saber.Methods.Start:Call()
        else
            if h == 1 then
                local X = FunctionsHandler.Saber.Methods.GetQuestplates:Call()
                for w, D in X do
                    SetTask('MainTask', "Saber Quest | Quest Plates | Touching " .. w .. "/5")
                    while CaculateDistance(D.Button.CFrame) > 20 do
                        task.wait()
                        TweenController.Create(D.Button.CFrame)
                    end
                    task.wait(1)
                end
            elseif h == 2 then
                SetTask('MainTask', 'Saber Quest | Torch Puzzle | Using Torch')
                Remotes.CommF_:InvokeServer("ProQuestProgress", 'GetTorch')
                task.wait(1)
                Remotes.CommF_:InvokeServer('ProQuestProgress', "DestroyTorch")
            elseif h == 3 then
                SetTask('MainTask', "Saber Quest | Sick Man | Helping with Cup")
                Remotes.CommF_:InvokeServer('ProQuestProgress', "GetCup")
                if ScriptStorage.Tools.Cup then
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Cup')
                    task.wait(1)
                    Remotes.CommF_:InvokeServer("ProQuestProgress", 'FillCup', LocalPlayer.Character.Cup)
                end
                Remotes.CommF_:InvokeServer("ProQuestProgress", 'SickMan')
            elseif h == 4 then
                SetTask('MainTask', 'Saber Quest | Rich Son | Getting Information')
                Remotes.CommF_:InvokeServer('ProQuestProgress', 'RichSon')
            elseif h == 5 then
                SetTask("MainTask", "Saber Quest | Mob Leader | Defeating Boss")
                CombatController.Attack('Mob Leader')
            elseif h == 6 then
                SetTask("MainTask", 'Saber Quest | Relic | Placing at Location')
                Remotes.CommF_:InvokeServer('ProQuestProgress', 'RichSon')
                Remotes.CommF_:InvokeServer("ProQuestProgress", "PlaceRelic")
            elseif h == 7 then
                SetTask('MainTask', "Saber Quest | Saber Expert | Final Battle")
                CombatController.Attack("Saber Expert")
            end
        end
    end)
    Remotes.RefreshQuestPro.OnClientEvent:Connect(FunctionsHandler.Saber.Methods.Refresh.Callback)

    MeleeLastCursor = 1
    FirstCall = true
    CanPurchase = {}

    
                                
local function SelectOwnedMeleeForMastery()
    local unavailable
    for _, style in ipairs(MeleesTable) do
        if style ~= "SanguineArt" and style ~= "Godhuman"
            and (ScriptStorage.Tools[style] or (ScriptStorage.Melees[style] or 0) > 0)
            and GetTrueMastery(style) < 400 then
            for _, container in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
                if container then
                    for _, tool in ipairs(container:GetChildren()) do
                        if tool:IsA("Tool") and CombatController.MeleeInternalName(tool.Name) == style then
                            return style, true
                        end
                    end
                end
            end
            unavailable = unavailable or style
        end
    end
    return unavailable, false
end

FunctionsHandler.MeleesController:RegisterMethod("Refresh", function()
    if not Config.Items.GodHuman then return false end
    local beli = ScriptStorage.PlayerData.Beli or (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Beli") and LocalPlayer.Data.Beli.Value) or 0
    local frags = ScriptStorage.PlayerData.Fragments or (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Fragments") and LocalPlayer.Data.Fragments.Value) or 0
    local heldTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    
    -- Sea 1 va Sea 2 deu co Dark Step Teacher.
    if not ScriptStorage.Tools["Black Leg"] and (ScriptStorage.Melees["Black Leg"] or 0) == 0 and beli >= 150000 and SeaIndex <= 2 then
        if not (_G.BlackLegCooldown and os.time() < _G.BlackLegCooldown) then
            return true
        end
    end
    if heldTool and heldTool.Name == "Combat" and ((ScriptStorage.Melees["Black Leg"] or 0) > 0 or ScriptStorage.Tools["Black Leg"]) then
        return true
    end

    -- KIỂM TRA MUA ELECTRO (Mad Scientist, 500k Beli):
    local hasElectro = ScriptStorage.Tools["Electro"] or (ScriptStorage.Melees and (ScriptStorage.Melees["Electro"] or 0) > 0)
    if not hasElectro and beli >= 500000 then
        local blackLegMas = GetTrueMastery("Black Leg")
        if blackLegMas >= 400 or (ScriptStorage.Melees and (ScriptStorage.Melees["Black Leg"] or 0) >= 400) or SeaIndex >= 2 then
            if not (_G.ElectroCooldown and os.time() < _G.ElectroCooldown) then
                return true
            end
        end
    end

    -- KIỂM TRA MUA FISHMAN KARATE (Water Kung-fu Teacher, 750k Beli):
    local hasFishman = ScriptStorage.Tools["Fishman Karate"] or (ScriptStorage.Melees and (ScriptStorage.Melees["Fishman Karate"] or 0) > 0)
    if not hasFishman and beli >= 750000 then
        local electroMas = GetTrueMastery("Electro")
        if electroMas >= 400 or (ScriptStorage.Melees and (ScriptStorage.Melees["Electro"] or 0) >= 400) or SeaIndex >= 2 then
            if not (_G.FishmanCooldown and os.time() < _G.FishmanCooldown) then
                return true
            end
        end
    end

    -- KIỂM TRA MUA VÕ CHƯA SỞ HỮU:
    -- 0. Dragon Claw / Dragon Breath (NPC Sabi, 1500 Fragments, có sẵn tại Sea 3 và Sea 2)
    local hasDragonClaw = ScriptStorage.Tools['Dragon Claw'] or (ScriptStorage.Melees['Dragon Claw'] or 0) > 0
    if frags >= 1500 and not hasDragonClaw then
        return true
    end

    -- 1. Electric Claw (Sea 3, Electro >= 400, 3M Beli, 5k Frags)
    local electroMas = GetTrueMastery("Electro")
    local hasElectricClaw = ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0
    if SeaIndex == 3 and electroMas >= 400 and beli >= 3000000 and frags >= 5000 and not hasElectricClaw then
        return true
    end

    -- 2. Sharkman Karate (Fishman Karate >= 400, 2.5M Beli, 5k Frags, mua ở Sea 2)
    local fishmanMas = GetTrueMastery("Fishman Karate")
    local hasSharkman = ScriptStorage.Tools['Sharkman Karate'] or (ScriptStorage.Melees['Sharkman Karate'] or 0) > 0
    if fishmanMas >= 400 and beli >= 2500000 and frags >= 5000 and not hasSharkman then
        return true
    end

    -- 3. Dragon Talon (Dragon Claw >= 400, 3M Beli, 5k Frags, Fire Essence, mua ở Sea 3 Haunted Castle)
    local dragonClawMas = GetTrueMastery("Dragon Claw")
    local hasDragonTalon = ScriptStorage.Tools['Dragon Talon'] or (ScriptStorage.Melees['Dragon Talon'] or 0) > 0
    local hasFireEssence = (ScriptStorage.Tools and ScriptStorage.Tools['Fire Essence']) or (LocalPlayer.Backpack:FindFirstChild("Fire Essence")) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Fire Essence")) or (GetMaterialCount and GetMaterialCount("Fire Essence") > 0)
    if SeaIndex == 3 and dragonClawMas >= 400 and beli >= 3000000 and frags >= 5000 and hasFireEssence and not hasDragonTalon then
        return true
    end

    -- 4. Nếu đã đủ hết võ đã sở hữu >= 400 mastery -> kiểm tra thiếu nguyên liệu Godhuman thì farm nguyên liệu trước!
    local hasGodhuman = ScriptStorage.Tools['Godhuman'] or (ScriptStorage.Melees['Godhuman'] or 0) > 0
    local ownedMeleeNeedingMas, available = SelectOwnedMeleeForMastery()
    if not ownedMeleeNeedingMas and Config and Config.Items and Config.Items.GodHuman and not hasGodhuman then
        local needMat = false
        for matName, matInfo in pairs(GodhumanMaterials or {}) do
            if GetMaterialCount(matName) < (matInfo[1] or 0) then
                needMat = true
                break
            end
        end
        GodHumanFlag = needMat
        if GodHumanFlag then
            ScriptStorage.FarmingMelee = nil
            return false -- Nhường cho LevelFarm farm đủ nguyên liệu Godhuman trước!
        end
    end

    -- 5. Superhuman (Black Leg, Electro, Fishman Karate, Dragon Claw >= 300, 3M Beli, mua ở Sea 2)
    local hasSuperhuman = ScriptStorage.Tools['Superhuman'] or (ScriptStorage.Melees['Superhuman'] or 0) > 0
    if not ownedMeleeNeedingMas and not hasSuperhuman and beli >= 3000000
        and GetTrueMastery("Black Leg") >= 300 and GetTrueMastery("Electro") >= 300
        and GetTrueMastery("Fishman Karate") >= 300 and GetTrueMastery("Dragon Claw") >= 300 then
        return true
    end

    -- 6. Death Step (Black Leg >= 400, 2.5M Beli, 5k Frags, mua ở Sea 2)
    local hasDeathStep = ScriptStorage.Tools['Death Step'] or (ScriptStorage.Melees['Death Step'] or 0) > 0
    if not ownedMeleeNeedingMas and not hasDeathStep and beli >= 2500000 and frags >= 5000
        and GetTrueMastery("Black Leg") >= 400 then
        return true
    end

    -- 7. Godhuman (Đủ 5 võ >= 400, 5M Beli, 5k Frags, đủ nguyên liệu)
    if SeaIndex == 3 and not hasGodhuman then
        local all5Melees400 = (GetTrueMastery("Superhuman") >= 400)
            and (GetTrueMastery("Death Step") >= 400)
            and (GetTrueMastery("Electric Claw") >= 400)
            and (GetTrueMastery("Sharkman Karate") >= 400)
            and (GetTrueMastery("Dragon Talon") >= 400)
        if all5Melees400 and beli >= 5000000 and frags >= 5000 then
            local ft = (GetMaterialCount and GetMaterialCount("Fish Tail")) or 0
            local ds = (GetMaterialCount and GetMaterialCount("Dragon Scale")) or 0
            local mo = (GetMaterialCount and GetMaterialCount("Magma Ore")) or 0
            local md = (GetMaterialCount and GetMaterialCount("Mystic Droplet")) or 0
            if ft >= 20 and ds >= 10 and mo >= 20 and md >= 10 then
                return true
            end
        end
    end

    -- Tìm võ ĐÃ SỞ HỮU mà chưa đạt 400 mastery:

    if ownedMeleeNeedingMas then
        ScriptStorage.FarmingMelee = ownedMeleeNeedingMas
        if available then
            CombatController.EquipMeleeStyle(ownedMeleeNeedingMas)
            return false -- Trả quyền cho LevelFarm để cày quái lên 400 mastery!
        end
        return true -- Owned in inventory, but must retrieve the tool first.
    else
        ScriptStorage.FarmingMelee = nil
        return false
    end
end)
            local meleeFallbackCF = {
                ["Superhuman"] = CFrame.new(-5004.72119140625, 370.42333984375, -3198.915283203125),
                ["Electro"] = CFrame.new(-4866.15039, 33.9298477, -4767.10254, -0.453972578, 0, -0.891015649, 0, 1, 0, 0.891015649, 0, -0.453972578),
            }
            -- Cake Prince flow: danh boss khi spawn, farm mob + nhan quest de nap guong
    local CakePrinceMobs = {"Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker"}
    local function GetCakeMob()
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            if table.find(CakePrinceMobs, m.Name) then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") then return m end
            end
        end
        return nil
    end
FunctionsHandler.MeleesController:RegisterMethod("Start", function()
    if not Config.Items.GodHuman then return end
    
    pcall(SyncMeleeMasteryFromInventory)
    
    local beli = ScriptStorage.PlayerData.Beli or (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Beli") and LocalPlayer.Data.Beli.Value) or 0
    local frags = ScriptStorage.PlayerData.Fragments or (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Fragments") and LocalPlayer.Data.Fragments.Value) or 0
    
    -- Cập nhật mastery của melee đang cầm nếu có
    local char = LocalPlayer.Character
    local heldTool = char and char:FindFirstChildOfClass("Tool")
    if heldTool and heldTool.ToolTip == "Melee" and heldTool.Name ~= "Combat" then
        local lvl = heldTool:FindFirstChild("Level")
        if lvl then
            ScriptStorage.Melees[heldTool.Name] = lvl.Value
            SaveMeleeCache()
        end
    end


    -- Mua Black Leg tai Dark Step Teacher cua sea hien tai.
    if not ScriptStorage.Tools["Black Leg"] and (ScriptStorage.Melees["Black Leg"] or 0) == 0 and beli >= 150000 and SeaIndex <= 2 then
        if _G.BlackLegCooldown and os.time() < _G.BlackLegCooldown then
            -- Tạm dừng mua Black Leg trong thời gian cooldown để tiếp tục cày cấp
        else
            _G.ActiveMeleeQuest = "Black Leg"
            pcall(function()
                if J and J.AbandonQuest then J.AbandonQuest() end
                Remotes.CommF_:InvokeServer("AbandonQuest")
            end)
            local darkStepTeacher = GetMeleeNPC("BlackLeg")
            local darkStepPos = darkStepTeacher and GetNPCPosition(darkStepTeacher)
            if not darkStepPos and SeaIndex == 1 then
                darkStepPos = CFrame.new(-983.617981, 12.4499969, 3990.46289)
            end
            if not darkStepPos then
                SetTask("MainTask", "Buying Melee | Waiting for Dark Step Teacher")
                _G.ActiveMeleeQuest = nil
                return
            end
            
            SetTask("MainTask", "Buying Melee | Flying to Dark Step Teacher")
            local flyDeadline = tick() + 35
            while CaculateDistance(darkStepPos) > 20 and tick() < flyDeadline do
                TweenController.Create(darkStepPos)
                task.wait(0.2)
            end
            
            if CaculateDistance(darkStepPos) <= 20 then
                SetTask("MainTask", "Buying Melee | Purchasing Black Leg")
                pcall(function()
                    Remotes.CommF_:InvokeServer("BuyBlackLeg")
                end)
                task.wait(0.8)
                RefreshInventory()
                if ScriptStorage.Tools["Black Leg"] or (ScriptStorage.Melees["Black Leg"] or 0) > 0 then
                    _G.BlackLegFailCount = 0
                    _G.BlackLegCooldown = nil
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Black Leg")
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                    _G.ActiveMeleeQuest = nil
                    return
                else
                    _G.BlackLegFailCount = (_G.BlackLegFailCount or 0) + 1
                    if _G.BlackLegFailCount >= 3 then
                        _G.BlackLegCooldown = os.time() + 180
                        _G.BlackLegFailCount = 0
                    end
                end
            end
            _G.ActiveMeleeQuest = nil
            return
        end
    end

    -- ƯU TIÊN MUA ELECTRO (Mad Scientist - 500k Beli):
    local hasElectro = ScriptStorage.Tools["Electro"] or (ScriptStorage.Melees and (ScriptStorage.Melees["Electro"] or 0) > 0)
    if not hasElectro and beli >= 500000 then
        local blackLegMas = GetTrueMastery("Black Leg")
        if blackLegMas >= 400 or (ScriptStorage.Melees and (ScriptStorage.Melees["Black Leg"] or 0) >= 400) or SeaIndex >= 2 then
            if _G.ElectroCooldown and os.time() < _G.ElectroCooldown then
                -- Cooldown
            else
                _G.ActiveMeleeQuest = "Electro"
                pcall(function()
                    if J and J.AbandonQuest then J.AbandonQuest() end
                    if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
                    Remotes.CommF_:InvokeServer("AbandonQuest")
                end)

                local madScientistCF = nil
                if SeaIndex == 2 then
                    madScientistCF = CFrame.new(-4866.15039, 33.9298477, -4767.10254, -0.453972578, 0, -0.891015649, 0, 1, 0, 0.891015649, 0, -0.453972578)
                elseif SeaIndex == 1 then
                    madScientistCF = CFrame.new(-211.5, 356.5, -5938.8)
                end

                pcall(function()
                    local t = GetMeleeNPC("Electro")
                    madScientistCF = (t and GetNPCPosition(t)) or madScientistCF
                end)

                if madScientistCF then
                    SetTask("MainTask", "Buying Melee | Flying to Mad Scientist (Electro)")
                    local flyDist = CaculateDistance(madScientistCF)
                    local flyDeadline = tick() + math.max(45, (flyDist / 150) + 20)
                    while CaculateDistance(madScientistCF) > 20 and tick() < flyDeadline do
                        if _G.Stop then _G.ActiveMeleeQuest = nil return end
                        TweenController.Create(madScientistCF + Vector3.new(0, 3, 0))
                        task.wait(0.2)
                    end

                    if CaculateDistance(madScientistCF) <= 25 then
                        SetTask("MainTask", "Buying Melee | Purchasing Electro")
                        pcall(function()
                            -- Gui ElectroQuestState 2 lan va Accept/Deliver truoc khi goi BuyElectro
                            Remotes.CommF_:InvokeServer("ElectroQuestState")
                            task.wait(0.25)
                            Remotes.CommF_:InvokeServer("ElectroQuestState")
                            task.wait(0.25)
                            Remotes.CommF_:InvokeServer("AcceptElectroQuest")
                            task.wait(0.25)
                            Remotes.CommF_:InvokeServer("DeliverLightningBolt")
                            task.wait(0.25)
                            Remotes.CommF_:InvokeServer("BuyElectro")
                        end)
                        task.wait(0.8)
                        RefreshInventory()
                        pcall(SyncMeleeMasteryFromInventory)
                        if ScriptStorage.Tools["Electro"] or (ScriptStorage.Melees and (ScriptStorage.Melees["Electro"] or 0) > 0) then
                            _G.ElectroFailCount = 0
                            _G.ElectroCooldown = nil
                            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Electro")
                            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                            _G.ActiveMeleeQuest = nil
                            return
                        else
                            _G.ElectroFailCount = (_G.ElectroFailCount or 0) + 1
                            if _G.ElectroFailCount >= 3 then
                                _G.ElectroCooldown = os.time() + 180
                                _G.ElectroFailCount = 0
                            end
                        end
                    end
                end
                _G.ActiveMeleeQuest = nil
                return
            end
        end
    end

    -- ƯU TIÊN MUA FISHMAN KARATE (Water Kung-fu Teacher - 750k Beli):
    local hasFishman = ScriptStorage.Tools["Fishman Karate"] or (ScriptStorage.Melees and (ScriptStorage.Melees["Fishman Karate"] or 0) > 0)
    if not hasFishman and beli >= 750000 then
        local electroMas = GetTrueMastery("Electro")
        if electroMas >= 400 or (ScriptStorage.Melees and (ScriptStorage.Melees["Electro"] or 0) >= 400) or SeaIndex >= 2 then
            if _G.FishmanCooldown and os.time() < _G.FishmanCooldown then
                -- Cooldown
            else
                _G.ActiveMeleeQuest = "Fishman Karate"
                pcall(function()
                    if J and J.AbandonQuest then J.AbandonQuest() end
                    if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
                    Remotes.CommF_:InvokeServer("AbandonQuest")
                end)

                local teacherCF = nil
                if SeaIndex == 2 then
                    teacherCF = CFrame.new(-4957.67041, 35.9498367, -4665.59961)
                elseif SeaIndex == 1 then
                    teacherCF = CFrame.new(61122.65234375, 18.4974422454834, 1569.3997802734375)
                end

                pcall(function()
                    local t = GetMeleeNPC("FishmanKarate")
                    teacherCF = (t and GetNPCPosition(t)) or teacherCF
                end)

                if teacherCF then
                    SetTask("MainTask", "Buying Melee | Flying to Water Kung-fu Teacher")
                    local flyDist = CaculateDistance(teacherCF)
                    local flyDeadline = tick() + math.max(45, (flyDist / 150) + 20)
                    while CaculateDistance(teacherCF) > 20 and tick() < flyDeadline do
                        if _G.Stop then _G.ActiveMeleeQuest = nil return end
                        TweenController.Create(teacherCF + Vector3.new(0, 3, 0))
                        task.wait(0.2)
                    end

                    if CaculateDistance(teacherCF) <= 25 then
                        SetTask("MainTask", "Buying Melee | Purchasing Fishman Karate")
                        pcall(function()
                            Remotes.CommF_:InvokeServer("BuyFishmanKarate")
                        end)
                        task.wait(0.8)
                        RefreshInventory()
                        pcall(SyncMeleeMasteryFromInventory)
                        if ScriptStorage.Tools["Fishman Karate"] or (ScriptStorage.Melees and (ScriptStorage.Melees["Fishman Karate"] or 0) > 0) then
                            _G.FishmanFailCount = 0
                            _G.FishmanCooldown = nil
                            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Fishman Karate")
                            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                            _G.ActiveMeleeQuest = nil
                            return
                        else
                            _G.FishmanFailCount = (_G.FishmanFailCount or 0) + 1
                            if _G.FishmanFailCount >= 3 then
                                _G.FishmanCooldown = os.time() + 180
                                _G.FishmanFailCount = 0
                            end
                        end
                    end
                end
                _G.ActiveMeleeQuest = nil
                return
            end
        end
    end

    -- KIỂM TRA MUA VÕ CHƯA SỞ HỮU TRƯỚC:
    -- 0. MUA DRAGON CLAW / DRAGON BREATH (NPC Sabi, 1500 Fragments, có sẵn tại Sea 3 và Sea 2):
    local hasDragonClaw = ScriptStorage.Tools['Dragon Claw'] or (ScriptStorage.Melees['Dragon Claw'] or 0) > 0
    if frags >= 1500 and not hasDragonClaw then
        _G.ActiveMeleeQuest = "Dragon Claw"
        pcall(function()
            if J and J.AbandonQuest then J.AbandonQuest() end
            if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
            Remotes.CommF_:InvokeServer("AbandonQuest")
        end)
        local sabiPos = (SeaIndex == 2 and CFrame.new(699.028992, 185.660995, 654.89502)) or CFrame.new(-4981.16211, 370.010986, -3208.33887)
        local sabiObj = GetMeleeNPC("DragonClaw")
        sabiPos = (sabiObj and GetNPCPosition(sabiObj)) or sabiPos

        if SeaIndex == 1 then
            SetTask("MainTask", "Dragon Breath | Sabi không có ở Sea 1...")
            SetTask("SubTask", "Đang dịch chuyển qua Second Sea (Dressrosa)")
            Remotes.CommF_:InvokeServer("TravelDressrosa")
            task.wait(5)
            return
        end

        SetTask("MainTask", "Buying Melee | Flying to Sabi (Dragon Breath)")
        local flyDeadline = tick() + 60
        while CaculateDistance(sabiPos) > 20 and tick() < flyDeadline do
            if _G.Stop then _G.ActiveMeleeQuest = nil return end
            TweenController.Create(sabiPos + Vector3.new(0, 5, 0))
            task.wait(0.2)
        end

        if CaculateDistance(sabiPos) <= 25 then
            SetTask("MainTask", "Buying Melee | Purchasing Dragon Breath")
            pcall(function()
                Remotes.CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "1")
                task.wait(0.5)
                Remotes.CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "2")
            end)
            task.wait(1)
            RefreshInventory()
            pcall(SyncMeleeMasteryFromInventory)
            if ScriptStorage.Tools["Dragon Claw"] or (ScriptStorage.Melees["Dragon Claw"] or 0) > 0 then
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Dragon Claw")
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                _G.ActiveMeleeQuest = nil
                return
            end
        end
        _G.ActiveMeleeQuest = nil
        return
    end

    -- 1. Electric Claw:
    local electroMas = GetTrueMastery("Electro")
    local hasElectricClaw = ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0
    if SeaIndex == 3 and electroMas >= 400 and beli >= 3000000 and frags >= 5000 and not hasElectricClaw then
        if FunctionsHandler.UtillyItemsActivitation and FunctionsHandler.UtillyItemsActivitation.Initalized then
            FunctionsHandler.UtillyItemsActivitation.Methods.Start:Call("Previous Hero")
            return
        end
    end

    -- KIỂM TRA MUA SHARKMAN KARATE (Sea 2 - Forgotten Island):
    local fishmanMas = GetTrueMastery("Fishman Karate")
    local hasSharkman = ScriptStorage.Tools['Sharkman Karate'] or (ScriptStorage.Melees['Sharkman Karate'] or 0) > 0
    if fishmanMas >= 400 and beli >= 2500000 and frags >= 5000 and not hasSharkman then
        local huntingTideKeeper = SeaIndex == 2 and _G.YamiHuntTideKeeper
        _G.ActiveMeleeQuest = huntingTideKeeper and nil or "Sharkman Karate"
        if not huntingTideKeeper then
            pcall(function()
                if J and J.AbandonQuest then J.AbandonQuest() end
                if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
                Remotes.CommF_:InvokeServer("AbandonQuest")
            end)
        end
        
        if SeaIndex == 3 then
            SetTask("MainTask", "Sharkman Karate | Đi sang Sea 2 để mua võ...")
            SetTask("SubTask", "Đang dịch chuyển qua Second Sea (Dressrosa)")
            Remotes.CommF_:InvokeServer("TravelDressrosa")
            task.wait(5)
            return
        elseif SeaIndex == 2 then
            local hasWaterKey = ScriptStorage.Tools['Water Key'] or LocalPlayer.Backpack:FindFirstChild("Water Key")
                or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Water Key"))
            if hasWaterKey then _G.YamiHuntTideKeeper = nil end
            if _G.YamiHuntTideKeeper then
                SetTask("MainTask", "Sharkman Karate | Đang săn Tide Keeper lấy Water Key...")
                local origin = workspace:FindFirstChild("_WorldOrigin")
                local spawns = origin and origin:FindFirstChild("EnemySpawns")
                local spawn = spawns and spawns:FindFirstChild("Tide Keeper [Lv. 1475] [Boss]")
                local spawnCF = spawn and spawn.CFrame or CFrame.new(-3760.416, 78.338, -11585.704)
                if CaculateDistance(spawnCF) > 150 then
                    SetTask("SubTask", "Đến gần điểm spawn Tide Keeper để tải boss...")
                    TweenController.Create(spawnCF + Vector3.new(0, 35, 0))
                    return
                end
                local tk = workspace.Enemies:FindFirstChild("Tide Keeper")
                if tk and tk:FindFirstChildOfClass("Humanoid") and tk.Humanoid.Health > 0 then
                    SetTask("SubTask", "Đánh Tide Keeper lấy Water Key")
                    _G.ActiveMeleeQuest = nil
                    CombatController._abortCombat = nil
                    CombatController.Attack("Tide Keeper")
                else
                    local countdown, remaining
                    if KaitunBossRespawnTimer then
                        countdown, remaining = KaitunBossRespawnTimer("Tide Keeper")
                    end
                    if remaining and remaining > 180 then
                        SetTask("SubTask", "Tide Keeper respawn " .. countdown .. " > 03:00 | hopping server")
                        if tick() >= (_G.YamiTideHopRetryAt or 0) then
                            _G.YamiTideHopRetryAt = tick() + 30
                            Hop.A(8)
                        end
                        return
                    end
                    SetTask("SubTask", "Chờ Tide Keeper xuất hiện" .. (countdown and " | Respawn: " .. countdown or " | kiểm tra boss"))
                    task.wait(1)
                end
                return
            end
            SetTask("MainTask", "Sharkman Karate | Bay tới Sharkman Teacher (Forgotten Island)")
            local daigrockCF = CFrame.new(-3050.2, 240.5, -10150.3)
            pcall(function()
                local t = GetMeleeNPC("SharkmanKarate")
                daigrockCF = (t and GetNPCPosition(t)) or daigrockCF
            end)
            
            local daigrockDist = CaculateDistance(daigrockCF)
            local flyDeadline = tick() + math.max(90, daigrockDist / 150 + 30)
            while CaculateDistance(daigrockCF) > 25 and tick() < flyDeadline do
                if _G.Stop then _G.ActiveMeleeQuest = nil return end
                TweenController.Create(daigrockCF)
                task.wait(0.2)
                pcall(function()
                    local t = GetMeleeNPC("SharkmanKarate")
                    daigrockCF = (t and GetNPCPosition(t)) or daigrockCF
                end)
            end
            
            if CaculateDistance(daigrockCF) <= 25 then
                SetTask("MainTask", "Sharkman Karate | Đang kiểm tra Sharkman Teacher...")
                local checkStatus = nil
                pcall(function() checkStatus = Remotes.CommF_:InvokeServer("BuySharkmanKarate", true) end)
                print("[Sharkman Karate] Check status:", checkStatus)
                
                local hasWaterKey = ScriptStorage.Tools['Water Key'] or (LocalPlayer.Backpack:FindFirstChild("Water Key")) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Water Key"))
                if typeof(checkStatus) == "string" and not hasWaterKey then
                    _G.YamiHuntTideKeeper = true
                    SetTask("SubTask", "Đến điểm spawn Tide Keeper")
                    return
                elseif hasWaterKey then
                    SetTask("MainTask", "Sharkman Karate | Nộp Water Key cho Sharkman Teacher...")
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Water Key")
                    pcall(function()
                        Remotes.CommF_:InvokeServer("BuySharkmanKarate", true)
                        Remotes.CommF_:InvokeServer("BuySharkmanKarate")
                    end)
                    task.wait(1)
                    RefreshInventory()
                end
                
                SetTask("MainTask", "Sharkman Karate | Đang mua võ Sharkman Karate...")
                pcall(function() Remotes.CommF_:InvokeServer("BuySharkmanKarate") end)
                task.wait(1)
                RefreshInventory()
                pcall(SyncMeleeMasteryFromInventory)
                
                if ScriptStorage.Tools['Sharkman Karate'] or (ScriptStorage.Melees['Sharkman Karate'] or 0) > 0 then
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Sharkman Karate")
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                    _G.ActiveMeleeQuest = nil
                    SetTask("MainTask", "Sharkman Karate | Đã có võ! Đang quay lại Sea 3 để cày cấp...")
                    Remotes.CommF_:InvokeServer("TravelZou")
                    task.wait(5)
                    return
                end
            end
            _G.ActiveMeleeQuest = nil
            return
        end
    end

    -- KIỂM TRA MUA DRAGON TALON (Sea 3 - Haunted Castle):
    local dragonClawMas = GetTrueMastery("Dragon Claw")
    local hasDragonTalon = ScriptStorage.Tools['Dragon Talon'] or (ScriptStorage.Melees['Dragon Talon'] or 0) > 0
    local hasFireEssence = (ScriptStorage.Tools and ScriptStorage.Tools['Fire Essence']) or (LocalPlayer.Backpack:FindFirstChild("Fire Essence")) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Fire Essence")) or (GetMaterialCount and GetMaterialCount("Fire Essence") > 0)
    if SeaIndex == 3 and dragonClawMas >= 400 and beli >= 3000000 and frags >= 5000 and hasFireEssence and not hasDragonTalon then
        _G.ActiveMeleeQuest = "Dragon Talon"
        pcall(function()
            if J and J.AbandonQuest then J.AbandonQuest() end
            if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
            Remotes.CommF_:InvokeServer("AbandonQuest")
        end)
        SetTask("MainTask", "Dragon Talon | Bay tới Uzoth (Haunted Castle)...")
        local uzothCF = CFrame.new(5661, 1210, 863)
        pcall(function()
            local u = GetMeleeNPC("DragonTalon")
            uzothCF = (u and GetNPCPosition(u)) or uzothCF
        end)
        local flyDeadline = tick() + 60
        while CaculateDistance(uzothCF) > 25 and tick() < flyDeadline do
            if _G.Stop then _G.ActiveMeleeQuest = nil return end
            TweenController.Create(uzothCF)
            task.wait(0.2)
        end
        if CaculateDistance(uzothCF) <= 25 then
            SetTask("MainTask", "Dragon Talon | Nộp Fire Essence và mua Dragon Talon...")
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Fire Essence")
            pcall(function()
                Remotes.CommF_:InvokeServer("BuyDragonTalon", true)
                Remotes.CommF_:InvokeServer("BuyDragonTalon")
            end)
            task.wait(1)
            RefreshInventory()
            pcall(SyncMeleeMasteryFromInventory)
            if ScriptStorage.Tools['Dragon Talon'] or (ScriptStorage.Melees['Dragon Talon'] or 0) > 0 then
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Dragon Talon")
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
            end
        end
        _G.ActiveMeleeQuest = nil
        return
    end

    -- KIỂM TRA MUA SUPERHUMAN (Mua lần đầu bắt buộc ở Sea 2 - Snow Mountain):
    local hasSuperhuman = ScriptStorage.Tools['Superhuman'] or (ScriptStorage.Melees['Superhuman'] or 0) > 0
    if not hasSuperhuman and beli >= 3000000
        and GetTrueMastery("Black Leg") >= 300 and GetTrueMastery("Electro") >= 300
        and GetTrueMastery("Fishman Karate") >= 300 and GetTrueMastery("Dragon Claw") >= 300 then
        _G.ActiveMeleeQuest = "Superhuman"
        pcall(function()
            if J and J.AbandonQuest then J.AbandonQuest() end
            if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
            Remotes.CommF_:InvokeServer("AbandonQuest")
        end)
        if SeaIndex ~= 2 then
            SetTask("MainTask", "Superhuman | Đang sang Sea 2 để mua Superhuman...")
            Remotes.CommF_:InvokeServer("TravelDressrosa")
            task.wait(5)
            _G.ActiveMeleeQuest = nil
            return
        end
        SetTask("MainTask", "Superhuman | Bay tới Martial Arts Master (Snow Mountain)...")
        local mamCF = CFrame.new(1375, 247, -5187)
        pcall(function()
            local npc = GetMeleeNPC("Superhuman")
            mamCF = (npc and GetNPCPosition(npc)) or mamCF
        end)
        local flyDeadline = tick() + 60
        while CaculateDistance(mamCF) > 25 and tick() < flyDeadline do
            if _G.Stop then _G.ActiveMeleeQuest = nil return end
            TweenController.Create(mamCF)
            task.wait(0.2)
        end
        if CaculateDistance(mamCF) <= 25 then
            SetTask("MainTask", "Superhuman | Đang mua Superhuman...")
            pcall(function()
                Remotes.CommF_:InvokeServer("BuySuperhuman", true)
                Remotes.CommF_:InvokeServer("BuySuperhuman")
            end)
            task.wait(1)
            RefreshInventory()
            pcall(SyncMeleeMasteryFromInventory)
            if ScriptStorage.Tools['Superhuman'] or (ScriptStorage.Melees['Superhuman'] or 0) > 0 then
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Superhuman")
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                if (tonumber(ScriptStorage.PlayerData.Level) or 0) >= 1500 then
                    SetTask("MainTask", "Superhuman | Đã có võ! Quay lại Sea 3...")
                    Remotes.CommF_:InvokeServer("TravelZou")
                    task.wait(5)
                end
            end
        end
        _G.ActiveMeleeQuest = nil
        return
    end

    -- KIỂM TRA MUA DEATH STEP (Mua lần đầu bắt buộc ở Sea 2 - Ice Castle):
    local hasDeathStep = ScriptStorage.Tools['Death Step'] or (ScriptStorage.Melees['Death Step'] or 0) > 0
    if not hasDeathStep and beli >= 2500000 and frags >= 5000 and GetTrueMastery("Black Leg") >= 400 then
        _G.ActiveMeleeQuest = "Death Step"
        pcall(function()
            if J and J.AbandonQuest then J.AbandonQuest() end
            if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
            Remotes.CommF_:InvokeServer("AbandonQuest")
        end)
        if SeaIndex ~= 2 then
            SetTask("MainTask", "Death Step | Đang sang Sea 2 để lấy Death Step...")
            Remotes.CommF_:InvokeServer("TravelDressrosa")
            task.wait(5)
            _G.ActiveMeleeQuest = nil
            return
        end
        local hasLibKey = ScriptStorage.Tools['Library Key'] or LocalPlayer.Backpack:FindFirstChild("Library Key") or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Library Key"))
        if hasLibKey then
            SetTask("MainTask", "Death Step | Đang mở khóa Library...")
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Library Key")
            pcall(function() Remotes.CommF_:InvokeServer("OpenLibrary") end)
            task.wait(0.5)
        end
        SetTask("MainTask", "Death Step | Bay tới Phoeyu, the Reformed (Ice Castle)...")
        local phoeyuCF = CFrame.new(6348, 297, -6760)
        pcall(function()
            local npc = GetMeleeNPC("DeathStep")
            phoeyuCF = (npc and GetNPCPosition(npc)) or phoeyuCF
        end)
        local flyDeadline = tick() + 60
        while CaculateDistance(phoeyuCF) > 25 and tick() < flyDeadline do
            if _G.Stop then _G.ActiveMeleeQuest = nil return end
            TweenController.Create(phoeyuCF)
            task.wait(0.2)
        end
        if CaculateDistance(phoeyuCF) <= 25 then
            local checkStatus = nil
            pcall(function() checkStatus = Remotes.CommF_:InvokeServer("BuyDeathStep", true) end)
            pcall(function() Remotes.CommF_:InvokeServer("BuyDeathStep") end)
            task.wait(1)
            RefreshInventory()
            pcall(SyncMeleeMasteryFromInventory)
            if ScriptStorage.Tools['Death Step'] or (ScriptStorage.Melees['Death Step'] or 0) > 0 then
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Death Step")
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                if SeaIndex == 2 and (tonumber(ScriptStorage.PlayerData.Level) or 0) >= 1500 then
                    SetTask("MainTask", "Death Step | Đã có võ! Quay lại Sea 3...")
                    Remotes.CommF_:InvokeServer("TravelZou")
                    task.wait(5)
                end
                _G.ActiveMeleeQuest = nil
                return
            elseif typeof(checkStatus) == "string" then
                if SeaIndex ~= 2 then
                    SetTask("MainTask", "Death Step | Chưa mở Library, sang Sea 2 đánh Awakened Ice Admiral...")
                    Remotes.CommF_:InvokeServer("TravelDressrosa")
                    task.wait(5)
                    _G.ActiveMeleeQuest = nil
                    return
                end
                local boss = workspace.Enemies:FindFirstChild("Awakened Ice Admiral")
                if boss and boss:FindFirstChildOfClass("Humanoid") and boss.Humanoid.Health > 0 then
                    SetTask("MainTask", "Death Step | Đánh Awakened Ice Admiral lấy Library Key...")
                    _G.ActiveMeleeQuest = nil
                    CombatController.Attack("Awakened Ice Admiral")
                    return
                else
                    local countdown, remaining
                    if KaitunBossRespawnTimer then
                        countdown, remaining = KaitunBossRespawnTimer("Awakened Ice Admiral")
                    end
                    if remaining and remaining > 180 and Config.Hop.Enabled ~= false then
                        SetTask("MainTask", "Death Step | Awakened Ice Admiral respawn " .. tostring(countdown) .. " | Hopping...")
                        if tick() >= (_G.YamiDeathStepHopAt or 0) then
                            _G.YamiDeathStepHopAt = tick() + 30
                            Hop.A(8)
                        end
                    else
                        SetTask("MainTask", "Death Step | Chờ Awakened Ice Admiral" .. (countdown and (" (" .. countdown .. ")") or ""))
                    end
                    _G.ActiveMeleeQuest = nil
                    return
                end
            end
        end
        _G.ActiveMeleeQuest = nil
        return
    end

    -- KIỂM TRA MUA GODHUMAN (Sea 3 - Floating Turtle):
    local hasGodhuman = ScriptStorage.Tools['Godhuman'] or (ScriptStorage.Melees['Godhuman'] or 0) > 0
    if SeaIndex == 3 and not hasGodhuman then
        local all5Melees400 = (GetTrueMastery("Superhuman") >= 400)
            and (GetTrueMastery("Death Step") >= 400)
            and (GetTrueMastery("Electric Claw") >= 400)
            and (GetTrueMastery("Sharkman Karate") >= 400)
            and (GetTrueMastery("Dragon Talon") >= 400)
        if all5Melees400 and beli >= 5000000 and frags >= 5000 then
            local ft = (GetMaterialCount and GetMaterialCount("Fish Tail")) or 0
            local ds = (GetMaterialCount and GetMaterialCount("Dragon Scale")) or 0
            local mo = (GetMaterialCount and GetMaterialCount("Magma Ore")) or 0
            local md = (GetMaterialCount and GetMaterialCount("Mystic Droplet")) or 0
            if ft >= 20 and ds >= 10 and mo >= 20 and md >= 10 then
                _G.ActiveMeleeQuest = "Godhuman"
                pcall(function()
                    if J and J.AbandonQuest then J.AbandonQuest() end
                    if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
                    Remotes.CommF_:InvokeServer("AbandonQuest")
                end)
                SetTask("MainTask", "Godhuman | Bay tới Ancient Monk (Floating Turtle)...")
                local monkCF = CFrame.new(-2880, 44, -10140)
                pcall(function()
                    local am = GetMeleeNPC("Godhuman")
                    monkCF = (am and GetNPCPosition(am)) or monkCF
                end)
                local flyDeadline = tick() + 60
                while CaculateDistance(monkCF) > 25 and tick() < flyDeadline do
                    if _G.Stop then _G.ActiveMeleeQuest = nil return end
                    TweenController.Create(monkCF)
                    task.wait(0.2)
                end
                if CaculateDistance(monkCF) <= 25 then
                    SetTask("MainTask", "Godhuman | Mua võ Godhuman (5M Beli + 5,000 Fragments)...")
                    pcall(function()
                        Remotes.CommF_:InvokeServer("BuyGodhuman", true)
                        Remotes.CommF_:InvokeServer("BuyGodhuman")
                    end)
                    task.wait(1)
                    RefreshInventory()
                    pcall(SyncMeleeMasteryFromInventory)
                    if ScriptStorage.Tools['Godhuman'] or (ScriptStorage.Melees['Godhuman'] or 0) > 0 then
                        FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Godhuman")
                        FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
                    end
                end
                _G.ActiveMeleeQuest = nil
                return
            end
        end
    end

    -- Tìm Melee ĐÃ SỞ HỮU chưa đạt 400 mastery theo thứ tự ưu tiên
    -- (TUYỆT ĐỐI KHÔNG chọn võ chưa sở hữu để cày mastery)
    local targetMelee, targetAvailable = SelectOwnedMeleeForMastery()
    local targetData = targetMelee and MeleePrices[targetMelee]
    local needFragForMelee = nil
    
    for _, X in ipairs(MeleesTable) do
        if X ~= "SanguineArt" and X ~= "Godhuman" then
            local Data = MeleePrices[X]
            if Data then
                local curMas = GetTrueMastery(X)
                local isOwned = ScriptStorage.Tools[X] or (ScriptStorage.Melees[X] or 0) > 0
                if not isOwned then
                    -- Quét xem melee này có cần Frag để mở khóa sau này không
                    if Data.Price and Data.Price.Fragments and frags < Data.Price.Fragments then
                        needFragForMelee = math.max(needFragForMelee or 0, Data.Price.Fragments)
                    end
                end
            end
        end
    end
    
    getgenv().KaitunNeedFragAmount = needFragForMelee
    
    if targetMelee and targetData then
        ScriptStorage.FarmingMelee = targetMelee
        local req = 400
        local curMas = GetTrueMastery(targetMelee)
        if not targetAvailable then
            SetTask("SubTask", "Retrieving " .. targetMelee .. " ( " .. curMas .. " / " .. req .. " )")
            local meleeId = targetData.Id or targetMelee:gsub("%s+", "")
            SetTask("MainTask", "Melee | Moving to NPC for " .. targetMelee)
            if TweenToMeleeNPC(meleeId) then
                SetTask("MainTask", "Melee | Retrieving " .. targetMelee)
                pcall(function() targetData.Buy(false) end)
                task.wait(0.5)
                if CombatController.EquipMeleeStyle(targetMelee) and targetMelee == "Black Leg" and SeaIndex == 1
                    and (tonumber(ScriptStorage.PlayerData.Level) or 0) >= 700 then
                    Remotes.CommF_:InvokeServer("TravelDressrosa")
                end
            end
            return
        end
        SetTask("SubTask", "Farming Mastery For " .. targetMelee .. " ( " .. curMas .. " / " .. req .. " )")
        
        -- Nếu chưa có trên người (đã mua trước đó, đổi lại miễn phí)
        if not ScriptStorage.Tools[targetMelee] then
            pcall(function()
                if targetData.Buy then
                    targetData.Buy(true)
                else
                    local mId = targetData.Id or targetMelee:gsub("%s+", "")
                    Remotes.CommF_:InvokeServer("Buy" .. mId, true)
                end
            end)
            task.wait(0.3)
            RefreshInventory()
        end
        if not CombatController.EquipMeleeStyle(targetMelee) then
            SetTask("SubTask", "Waiting to equip " .. targetMelee)
            return
        end
        return
    else
        -- Tất cả võ đã sở hữu đều đã đạt >= 400 mastery!
        ScriptStorage.FarmingMelee = nil
        SetTask("SubTask", "")
        local hasGodhuman = ScriptStorage.Tools['Godhuman'] or (ScriptStorage.Melees['Godhuman'] or 0) > 0
        if Config and Config.Items and Config.Items.GodHuman and not hasGodhuman then
            local all5 = (GetTrueMastery("Superhuman") >= 400)
                and (GetTrueMastery("Death Step") >= 400)
                and (GetTrueMastery("Electric Claw") >= 400)
                and (GetTrueMastery("Sharkman Karate") >= 400)
                and (GetTrueMastery("Dragon Talon") >= 400)
            if all5 then
                local needMat = false
                for matName, matInfo in pairs(GodhumanMaterials or {}) do
                    if GetMaterialCount(matName) < (matInfo[1] or 0) then
                        needMat = true
                        break
                    end
                end
                GodHumanFlag = needMat
                if frags < 5000 then
                    getgenv().KaitunNeedFragAmount = math.max(tonumber(getgenv().KaitunNeedFragAmount) or 0, 5000)
                end
            end
        end
    end

    if FirstCall then
        FirstCall = false
        return
    end
    FarmingItem = nil
    for h, h in ScriptStorage.Backpack do
        if h.Type == "Sword" then
            if h.Name == "Yama" or h.Name == "Tushita" then
                MasteryRequirement = 350
            else
                for X, X in h.MasteryRequirements do MasteryRequirement = X end
            end
            if h.Mastery < MasteryRequirement then
                if h.Name == "Yama" or h.Name == "Tushita" then
                    FarmingItem = {h.Name, h.Mastery, MasteryRequirement}
                    break
                end
            end
        end
    end
    if FarmingItem then
        SetTask("SubTask", "Farming mastery for " .. FarmingItem[1] .. " ( " .. FarmingItem[2] .. " / " .. FarmingItem[3] .. " )")
        if not ScriptStorage.Tools[FarmingItem[1]] then Remotes.CommF_:InvokeServer("LoadItem", FarmingItem[1]) end
        ScriptStorage.ForceToUseSword = FarmingItem
    end
end)

FunctionsHandler.KataFragTask:RegisterMethod("Refresh", function()
    if SeaIndex ~= 3 then return false end
    local myLvl = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Level) or (game.Players.LocalPlayer:FindFirstChild("Data") and game.Players.LocalPlayer.Data:FindFirstChild("Level") and game.Players.LocalPlayer.Data.Level.Value) or 0
    if myLvl < 2000 then return false end

    -- [ƯU TIÊN TUYỆT ĐỐI CHO LEVEL 2800 & GODHUMAN MASTERY]
    local hasGodhuman = ScriptStorage.Tools['Godhuman'] or (ScriptStorage.Melees and (ScriptStorage.Melees['Godhuman'] or 0) > 0)
    if hasGodhuman then
        for _, m in ipairs({"Black Leg", "Electro", "Fishman Karate", "Dragon Claw", "Superhuman", "Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon"}) do
            ScriptStorage.Melees[m] = math.max(ScriptStorage.Melees[m] or 400, 400)
        end
        if myLvl < MaxLevel and not getgenv().AutoCakePrince then
            return false
        end
    end

    -- Đang ở trong Raid thì không farm Kata
    if IsInRaid and IsInRaid() then return false end
    local inRaidNow = nil
    pcall(function()
        if FunctionsHandler.RaidController and FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland then
            inRaidNow = FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call()
        end
    end)
    if inRaidNow then return false end

    -- Nếu boss Cake Prince hoặc Dough King ĐÃ XUẤT HIỆN SẴN trên server hiện tại -> Đánh ngay!
    if CombatController and CombatController.FindCakeBoss and CombatController.FindCakeBoss() then
        return true
    end
    if Config.Hop.Enabled == false then return false end

    -- Nếu bật thủ công AutoCakePrince thì vẫn tôn trọng
    if getgenv().AutoCakePrince == true then
        return true
    end

    -- [TỐI ƯU HÓA LOGIC THEO YÊU CẦU]:
    -- Bước 1: Kiểm tra xem có võ ĐÃ SỞ HỮU nào chưa đạt 400 mastery không
    local ownedMeleeNeedingMas = SelectOwnedMeleeForMastery()

    -- NẾU CÒN VÕ < 400 MASTERY:
    -- -> Tuyệt đối KHÔNG hop Cake Prince! Nhường quyền hoàn toàn cho LevelFarm để cày quái lên 400 mas!
    if ownedMeleeNeedingMas then
        ScriptStorage.FarmingMelee = ownedMeleeNeedingMas
        return false
    end

    -- Bước 2: TẤT CẢ VÕ ĐÃ SỞ HỮU ĐỀU ĐÃ ĐẠT >= 400 MASTERY!
    -- Lúc này mới kiểm tra võ tiếp theo chưa sở hữu xem có bị thiếu Fragment không:
    local frags = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Fragments) or (game.Players.LocalPlayer:FindFirstChild("Data") and game.Players.LocalPlayer.Data:FindFirstChild("Fragments") and game.Players.LocalPlayer.Data.Fragments.Value) or 0
    local nextMeleeNeedFrag = 0

    for _, X in ipairs(MeleesTable) do
        if X ~= "SanguineArt" then
            local isOwned = ScriptStorage.Tools[X] or (ScriptStorage.Melees[X] or 0) > 0
            if not isOwned then
                local Data = MeleePrices[X]
                if Data and Data.Price and Data.Price.Fragments then
                    if frags < Data.Price.Fragments then
                        nextMeleeNeedFrag = Data.Price.Fragments
                        break -- Chỉ xét võ tiếp theo chưa mua
                    end
                end
            end
        end
    end

    getgenv().KaitunNeedFragAmount = nextMeleeNeedFrag

    -- Nếu thiếu Fragment để mua võ tiếp theo -> Chỉ bật KataFragTask khi Config.Hop.FarmFrag == "CakePrince"
    local farmFragMode = tostring((Config and Config.Hop and Config.Hop.FarmFrag) or "Fruit"):lower()
    if farmFragMode == "cakeprince" and nextMeleeNeedFrag > 0 and frags < nextMeleeNeedFrag then
        return true
    end

    -- Nếu đã đủ Fragment (hoặc không cần Fragment) -> Không farm Cake Prince!
    return false
end)

FunctionsHandler.KataFragTask:RegisterMethod("Start", function()
    if Config.Hop.Enabled == false then
        local boss=CombatController.FindCakeBoss and CombatController.FindCakeBoss()
        if boss then
            SetTask("MainTask", "Cake Prince | Attacking available boss")
            CombatController.Attack(boss)
        end
        return
    end
    local frags = (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Fragments) or (game.Players.LocalPlayer:FindFirstChild("Data") and game.Players.LocalPlayer.Data:FindFirstChild("Fragments") and game.Players.LocalPlayer.Data.Fragments.Value) or 0
    local farmingMelee = ScriptStorage and ScriptStorage.FarmingMelee
    local curMas = (farmingMelee and ScriptStorage.Melees and ScriptStorage.Melees[farmingMelee]) or 0
    if farmingMelee then
        SetTask("MainTask", "Cake Prince Hop | Cày võ " .. tostring(farmingMelee) .. " (" .. tostring(curMas) .. "/400)")
    else
        SetTask("MainTask", "Farm Frag | Cake Prince (" .. tostring(frags) .. " frags)")
    end

    -- Quản lý vòng đời server join để không hop vội vàng
    if getgenv()._LastCakeJobId ~= game.JobId then
        getgenv()._LastCakeJobId = game.JobId
        getgenv()._JoinCakeServerTime = os.time()
        getgenv()._InsideMirrorSince = nil
        getgenv()._ArrivedCenterTime = nil
        getgenv().KaitunCakeProg = nil
        getgenv().KaitunCakeRawSpawner = nil
        getgenv().KaitunCakeProgAt = 0
    end

    local lp = game.Players.LocalPlayer
    local char = lp and lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    -- 1. Ưu tiên TUYỆT ĐỐI cho Top Priority Boss: Dough King, rip_indra True Form, Tyrant of the Skies
    local prioBoss, prioBossName = CombatController.FindTopPriorityBoss and CombatController.FindTopPriorityBoss()
    if prioBoss then
        warn("[KataFragTask] Phat hien Top Priority Boss: " .. tostring(prioBossName))
        SetTask("MainTask", "Priority Boss | " .. tostring(prioBossName))
        CombatController.Attack(prioBoss)
        return
    end

    -- 2. Ưu tiên TIẾP THEO: Cake Prince (hoặc Dough King)
    local cpBoss, cpName = CombatController.FindCakePrince and CombatController.FindCakePrince()
    if cpBoss then
        warn("[KataFragTask] Phat hien " .. tostring(cpName) .. " -> Danh ngay!")
        SetTask("MainTask", "Fight | " .. tostring(cpName))
        CombatController.Attack(cpBoss)
        return
    end

    -- 3. NẾU ĐANG Ở TRONG PHÒNG GƯƠNG (MIRROR DIMENSION: Y > 3500)
    if hrp and hrp.Position.Y > 3500 then
        local arenaCenter = Vector3.new(-2113, 4676, -15137)
        local distToCenter = (hrp.Position - arenaCenter).Magnitude

        -- Nếu chưa tới gần tâm sàn đấu: Bay về tâm sàn đấu để load boss
        if distToCenter > 40 then
            SetTask("MainTask", "Mirror Dimension | Bay vao tam san dau...")
            TweenController.Create(CFrame.new(arenaCenter))
            return
        end

        -- Đã ở tâm sàn đấu: Chờ 0.8s để streaming tải model boss
        if not getgenv()._ArrivedCenterTime then
            getgenv()._ArrivedCenterTime = os.time()
            task.wait(0.8)
            return
        end

        local cpBoss2, cpName2 = CombatController.FindCakePrince and CombatController.FindCakePrince()
        if cpBoss2 then
            getgenv()._ArrivedCenterTime = nil
            warn("[KataFragTask] Phat hien " .. tostring(cpName2) .. " -> Danh ngay!")
            SetTask("MainTask", "Fight | " .. tostring(cpName2))
            CombatController.Attack(cpBoss2)
            return
        end

        -- Thật sự không có Cake Prince trong Mirror Dimension -> Hop API ngay lập tức
        warn("[KataFragTask] Khong co Cake Prince trong Mirror Dimension -> Hop API ngay!")
        SetTask("MainTask", "Hop Cake Prince | Kurinian API...")
        getgenv()._ArrivedCenterTime = nil
        if ParseCurrentQuest and ParseCurrentQuest() and J and J.AbandonQuest then
            pcall(J.AbandonQuest)
        end
        if TweenController and TweenController.StopMovement then
            TweenController.StopMovement()
        end
        Hop.API("cakeprince", 12, 10)
        task.wait(1)
        return
    end

    -- 4. NẾU Ở NGOÀI (Y <= 3500): Kiểm tra Spawner progress
    local prog = getgenv().KaitunCakeProg
    getgenv().KaitunCakeProgAt = getgenv().KaitunCakeProgAt or 0
    local rawSpawner = getgenv().KaitunCakeRawSpawner
    if os.time() - getgenv().KaitunCakeProgAt > 3 or not rawSpawner then
        getgenv().KaitunCakeProgAt = os.time()
        pcall(function()
            local res = Remotes.CommF_:InvokeServer("CakePrinceSpawner", true)
            if res then
                rawSpawner = tostring(res)
                getgenv().KaitunCakeRawSpawner = rawSpawner
                local lower = rawSpawner:lower()
                local isNotOpen = lower:find("still need") or lower:find("more enemies")
                if not isNotOpen and (lower:find("open") or lower:find("dimension") or lower:find("rift") or lower:find("inside") or lower:find("ready") or lower:find("he is here") or lower:find("arrived") or lower:find("cake prince") or lower:find("dough king")) then
                    prog = 0
                    getgenv().KaitunCakeProg = 0
                else
                    local p = tonumber(string.match(rawSpawner, "(%d+)%s*more") or string.match(rawSpawner, "%d+"))
                    if p then prog = p; getgenv().KaitunCakeProg = p end
                end
            end
        end)
    end

    -- Kiểm tra xem cổng BigMirror có thực sự xuất hiện không hoặc spawner báo mở
    local hasBigMirror = workspace.Map:FindFirstChild("CakeLoaf") and workspace.Map.CakeLoaf:FindFirstChild("BigMirror")
    local lowerRaw = (rawSpawner and rawSpawner:lower()) or ""
    local isPortalOpen = (hasBigMirror ~= nil) or (prog == 0) or (rawSpawner and not (lowerRaw:find("still need") or lowerRaw:find("more enemies")) and (lowerRaw:find("open") or lowerRaw:find("dimension") or lowerRaw:find("rift") or lowerRaw:find("inside") or lowerRaw:find("ready")))

    if isPortalOpen then
        if hrp and hrp.Position.Y < 3500 then
            SetTask("MainTask", "Cake Prince | Cổng mở -> Bay vao Mirror Dimension...")
            local gateCF = CFrame.new(-2151.82, 149.32, -12404.9)
            TweenController.Create(gateCF)
            if (hrp.Position - gateCF.Position).Magnitude <= 25 then
                pcall(function()
                    local mirrorPart = nil
                    if workspace.Map:FindFirstChild("CakeLoaf") and workspace.Map.CakeLoaf:FindFirstChild("BigMirror") then
                        local bm = workspace.Map.CakeLoaf.BigMirror
                        mirrorPart = bm:FindFirstChild("Main") or bm:FindFirstChildWhichIsA("BasePart")
                    end
                    if mirrorPart and firetouchinterest then
                        firetouchinterest(hrp, mirrorPart, 0)
                        task.wait(0.1)
                        firetouchinterest(hrp, mirrorPart, 1)
                    end
                end)
                task.wait(0.5)
            end
            return
        end
    end

    -- Nếu vừa vào server và chưa có dữ liệu spawner, chờ tối đa 4 giây để nhận phản hồi từ server
    if not rawSpawner then
        local joinElapsed = os.time() - (getgenv()._JoinCakeServerTime or 0)
        if joinElapsed < 4 then
            SetTask("MainTask", "Cake Prince | Kiem tra trang thai server...")
            task.wait(0.5)
            return
        end
    end

    -- 5. SERVER KHÔNG CÓ CỔNG MỞ VÀ KHÔNG CÓ BOSS -> HOP QUA KURINIAN API
    warn("[KataFragTask] Server chua co Cake Prince (" .. tostring(rawSpawner or "chua ro") .. ") -> Hop tim server co Cake Prince bang API...")
    SetTask("MainTask", "Hop Cake Prince | Kurinian API...")

    -- Hủy quest cũ nếu có để không bị kẹt quest
    if ParseCurrentQuest and ParseCurrentQuest() and J and J.AbandonQuest then
        pcall(J.AbandonQuest)
    end
    if TweenController and TweenController.StopMovement then
        TweenController.StopMovement()
    end

    local hopped = Hop.API("cakeprince", 12, 15)
    if not hopped then
        warn("[KataFragTask] Chua tim duoc server Cake Prince phu hop, se thu lai...")
        task.wait(2)
    end
end)
    local _IceAdmiralWaitStart = nil
    FunctionsHandler.SecondSeaPuzzle:RegisterMethod('Refresh', function()
        if ScriptStorage.PlayerData.Level < 700 or SeaIndex ~= 1 then return end
        if FunctionsHandler.SecondSeaPuzzle:Get('IsCompleted') then return end
        local k = nil
        pcall(function()
            k = Remotes.CommF_:InvokeServer('DressrosaQuestProgress')
        end)
        
        local Result = nil
        if type(k) == "table" then
            if not k.TalkedDetective then Result = 1
            elseif not k.KilledIceBoss then Result = 2
            else Result = 3 end
        else
            if k == 0 then Result = 1
            elseif k == 1 then Result = 2
            elseif k == 2 then Result = 3
            else Result = 1 end
        end

        FunctionsHandler.SecondSeaPuzzle:Set("CurrentProgressLevel", Result)
        FunctionsHandler.SecondSeaPuzzle:Set('LastestRefreshSenque', os.time())
        return Result
    end)
    FunctionsHandler.SecondSeaPuzzle:RegisterMethod("Start", function()
        local k = FunctionsHandler.SecondSeaPuzzle:Get('CurrentProgressLevel')
        FunctionsHandler.SecondSeaPuzzle:Set('CurrentProgressLevel', nil)
        if not k then
            k = FunctionsHandler.SecondSeaPuzzle.Methods.Refresh:Call()
            if not k then return end
        end
        if k == 1 then
            SetTask('MainTask', "Auto Second Sea - Talk To Detective")
            local detPos = CFrame.new(4849.2, 5.65, 743.5)
            local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp and (hrp.Position - detPos.Position).Magnitude > 50 then
                TweenController.Create(detPos)
            else
                Remotes.CommF_:InvokeServer('DressrosaQuestProgress', 'Detective')
                task.wait(1)
                Remotes.CommF_:InvokeServer('DressrosaQuestProgress', 'UseKey')
            end
        elseif k == 2 then
            Remotes.CommF_:InvokeServer('DressrosaQuestProgress', 'UseKey')
            SetTask("MainTask", "Auto Second Sea - Defeating Ice Admiral")
            local iceAdmiral = workspace.Enemies:FindFirstChild("Ice Admiral")
            if iceAdmiral and iceAdmiral:FindFirstChildOfClass("Humanoid") and iceAdmiral.Humanoid.Health > 0 then
                _IceAdmiralWaitStart = nil
                CombatController.Attack("Ice Admiral")
            else
                local caveDoor = CFrame.new(1347, 37, -1325)
                local bossSpawn = CFrame.new(1212, 28, -1429)
                local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - caveDoor.Position).Magnitude > 60 then
                    TweenController.Create(caveDoor)
                else
                    TweenController.Create(bossSpawn)
                    if not _IceAdmiralWaitStart then _IceAdmiralWaitStart = tick() end
                    if tick() - _IceAdmiralWaitStart > 45 then
                        SetTask("MainTask", "Auto Second Sea - Ice Admiral chưa spawn, đang đổi server...")
                        _IceAdmiralWaitStart = nil
                        if Hop and Hop.A then
                            Hop.A()
                        elseif Lowhop then
                            Lowhop()
                        end
                        task.wait(5)
                        return
                    else
                        SetTask("MainTask", string.format("Auto Second Sea - Chờ Ice Admiral spawn (%ds)...", math.max(0, math.floor(45 - (tick() - _IceAdmiralWaitStart)))))
                    end
                end
            end
        elseif k == 3 then
            SetTask("MainTask", "Auto Second Sea - Teleporting to Second Sea")
            Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
            task.wait(1)
            Remotes.CommF_:InvokeServer("TravelDressrosa")
            FunctionsHandler.SecondSeaPuzzle:Set("IsCompleted", true)
        end
    end)
    FunctionsHandler.ColosseumPuzzle:RegisterMethod("Refresh", function()
        if SeaIndex ~= 2 then return end
        if (tonumber(ScriptStorage.PlayerData.Level) or 0) < 850 then return end
        local progress = tonumber(Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo"))
        if progress == 0 then return 1 end
        if progress == 1 then return 2 end
        if progress == 2 then return 3 end
        return nil
    end)
    FunctionsHandler.ColosseumPuzzle:RegisterMethod('Start', function(k)
        print("Progress : ", k)
        if not k then
            FunctionsHandler.ColosseumPuzzle.Methods.Refresh:Call()
            return FunctionsHandler.ColosseumPuzzle.Methods.Start:Call()
        elseif k == 1 then
            SetTask("MainTask", 'Auto Bartilo Quest - Defeating 50x Swan Pirate')
            local h, X = J:GetCurrentClaimQuest()
            if h then
                if not string.find(X, '50') then
                    J.AbandonQuest()
                else
                    if CombatController then CombatController._abortCombat = nil end
                    local swanMob = (CombatController.FindAliveMob and CombatController.FindAliveMob("Swan Pirate")) or (CombatController.Search and CombatController.Search({"Swan Pirate"}))
                    if not swanMob then
                        local camp = CombatController.GetBestSubCamp and CombatController.GetBestSubCamp("Swan Pirate")
                        local targetCF = (camp and camp.center and CFrame.new(camp.center.X, (camp.floorY or camp.center.Y) + 18, camp.center.Z)) or CFrame.new(1017, 91, 1131)
                        TweenController.Create(targetCF)
                    end
                    CombatController.Attack("Swan Pirate")
                end
            else
                J.StartQuest('BartiloQuest', 1)
            end
        elseif k == 2 then
            SetTask('MainTask', "Auto Bartilo Quest - Defeating Jeremy")
            local enemies = workspace:FindFirstChild("Enemies")
            local boss = enemies and enemies:FindFirstChild("Jeremy")
            local hum = boss and boss:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                CombatController.Attack("Jeremy")
            else
                local center = CFrame.new(2200, 449, 752)
                TweenController.Create(center)
                local now = os.clock()
                local since = FunctionsHandler.ColosseumPuzzle:Get("JeremyWaitSince")
                if not since then FunctionsHandler.ColosseumPuzzle:Set("JeremyWaitSince", now) end
                SetTask("MainTask", "Bartilo | Waiting for Jeremy; searching server after 30s")
                if since and now - since >= 30 then
                    FunctionsHandler.ColosseumPuzzle:Set("JeremyWaitSince", now)
                    Hop.A(10)
                end
            end
        elseif k == 3 then
            SetTask("MainTask", "Bartilo | Completing plate puzzle")
            pcall(function()
                Remotes.CommF_:InvokeServer("BartiloQuestProgress", "DidPlates")
            end)
            task.wait(0.25)
            local quickProgress = tonumber(Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo"))
            FunctionsHandler.ColosseumPuzzle:Set("PuzzleProgress", quickProgress)
            if quickProgress == 3 then
                SetTask("MainTask", "Bartilo | Completed")
                return
            end
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not root or not hum or hum.Health <= 0 then return end
            local entrance = CFrame.new(-1837.46155, 44.2921753, 1656.1987)
            if (root.Position - entrance.Position).Magnitude > 100 then
                TweenController.Create(entrance)
                return
            end
            local map = workspace:FindFirstChild("Map")
            local dressrosa = map and map:FindFirstChild("Dressrosa")
            local plates = dressrosa and dressrosa:FindFirstChild("BartiloPlates")
            if not plates then SetTask("MainTask", "Bartilo | Waiting for plates to load"); return end
            for i = 1, 8 do
                if not plates:FindFirstChild("Plate" .. i) then return end
            end
            TweenController.StopMovement()
            CombatController._fixedAnchorPos = nil
            local plate, i
            for index = 1, 8 do
                local candidate = plates:FindFirstChild("Plate" .. index)
                local color = candidate.BrickColor.Name
                if color == "Silver flip/flop" then
                    plate, i = candidate, index
                    break
                elseif color ~= "Olivine" then
                    SetTask("MainTask", "Bartilo | Unknown Plate " .. index .. " color: " .. color)
                    return
                end
            end
            if not plate then
                SetTask("MainTask", "Bartilo | All plates lit; waiting for server progress")
                return
            end
            SetTask("MainTask", "Bartilo | Plate " .. i .. "/8")
            -- Silver is untouched; Olivine confirms this plate was activated.
            root.CFrame = plate.CFrame * CFrame.new(0, 0, 3)
            root.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.15)
            root.CFrame = plate.CFrame
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(plate, root, 0)
                    task.wait(0.15)
                    firetouchinterest(plate, root, 1)
                end)
            end
            task.wait(0.4)
            local progress = tonumber(Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo"))
            FunctionsHandler.ColosseumPuzzle:Set("PuzzleProgress", progress)
            if progress == 3 then
                SetTask("MainTask", "Bartilo | Completed")
            elseif plate.BrickColor.Name == "Olivine" then
                SetTask("MainTask", "Bartilo | Plate " .. i .. "/8 activated")
            else
                SetTask("MainTask", "Bartilo | Retrying Plate " .. i .. "/8")
            end
        end
    end)
 ---------

do
    local previous=getgenv().__KaitunWorldIndex
    if previous and previous.Destroy then previous:Destroy() end
end
function KaitunWorldIndex()
    local env=getgenv()
    local cached=env.__KaitunWorldIndex
    if cached then return cached end
    local index={Chests={},Fruits={},Connections={}}
    env.__KaitunWorldIndex=index
    local function add(object)
        if object:IsA("BasePart") and (object.Name=="Chest1" or object.Name=="Chest2" or object.Name=="Chest3") then
            index.Chests[object]=true
        elseif object:IsA("Tool") then
            index.Fruits[object]=true
        end
    end
    index.Connections[1]=workspace.DescendantAdded:Connect(add)
    index.Connections[2]=workspace.DescendantRemoving:Connect(function(object)
        index.Chests[object]=nil;index.Fruits[object]=nil
    end)
    function index:Destroy()
        for _,connection in ipairs(self.Connections) do connection:Disconnect() end
        table.clear(self.Chests);table.clear(self.Fruits)
        if env.__KaitunWorldIndex==self then env.__KaitunWorldIndex=nil end
    end
    local started=os.clock()
    for _,object in ipairs(workspace:GetDescendants()) do
        add(object)
        if os.clock()-started>=0.002 then task.wait();started=os.clock() end
    end
    return index
end
function KaitunNearestIndexedChest()
    local char=game.Players.LocalPlayer.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local best,distance=nil,math.huge
    for chest in pairs(KaitunWorldIndex().Chests) do
        if chest.Parent and chest.CanTouch then
            local delta=(root.Position-chest.Position).Magnitude
            if delta<distance then best,distance=chest,delta end
        end
    end
    return best
end

local function GetNearestChests() return KaitunNearestIndexedChest() end
function checksafezone(p)
    if game.Players.LocalPlayer.Character.Humanoid.Health > 0 then
        for i, v in pairs(game:GetService('Workspace')['_WorldOrigin'].SafeZones:GetChildren()) do
            if v:IsA('Part') then
                if p and p:FindFirstChild('HumanoidRootPart') and (v.Position - p.HumanoidRootPart.Position).magnitude <=
                    200 and p.Humanoid.Health / p.Humanoid.MaxHealth >= 90 / 100 then
                    return true
                end
            end
        end
    end
    return false
end
BlacklistedPlayers = { LocalPlayer.Name }

function GetSkyRacePlayer()
    for _, Player in game.Players:GetPlayers() do
        if Player and Player.Character then
            local Humanoid = Player.Character:FindFirstChildOfClass('Humanoid')
            if not table.find(BlacklistedPlayers, Player.Name) and Humanoid and Humanoid.Health > 0 then
                Hop.A()
                if Player.Data.Race.Value == 'Skypiea' and not Player:GetAttribute('IslandRaiding') then
                    print(3)
                    if not checksafezone(Player) and CaculateDistance(Player.Character.HumanoidRootPart.CFrame) < 12000 and
                        Player.Character.HumanoidRootPart.CFrame.Y > 0 then
                        print(4)
                        table.insert(BlacklistedPlayers, Player.Name)
                        return Player
                    end
                end
            end
        end
    end
end

function GetPlayerBoat()
    for _, boat in workspace.Boats:GetChildren() do
        if boat:IsA('Model') then
            local Owner = boat:FindFirstChild('Owner')
            local HD = boat:FindFirstChildOfClass('Humanoid')

            if Owner and HD and tostring(Owner.Value) == game.Players.LocalPlayer.Name and HD.Value > 0 then
                return boat
            end
        end
    end
end

function SendKey(key, hold)
    (function()
        game:GetService('VirtualInputManager'):SendKeyEvent(true, key, false, game)
        task.wait(hold)
        game:GetService('VirtualInputManager'):SendKeyEvent(false, key, false, game)
    end)()
end

function GetSeabeast()
    for _, Sieubeo in workspace.SeaBeasts:GetChildren() do
        if Sieubeo:FindFirstChild('Health').Value > 30000 then
            return Sieubeo
        end
    end
end

local MT = getrawmetatable(game)
local OldNameCall = MT.__namecall
setreadonly(MT, false)
MT.__namecall = newcclosure(function(self, ...)
    local Method = getnamecallmethod()
    local Args = { ... }
    if Method == 'FireServer' and self.Name == 'RemoteEvent' then
        if getgenv().LastestLockDate and os.time() - LastestLockDate < 3 then
            Args[1] = getgenv().LockPosition
        end
    end

    return OldNameCall(self, unpack(Args))
end)
FunctionsHandler.EvoRace:RegisterMethod("Refresh", function()
        if ScriptStorage.PlayerData.Level < MaxLevel then return end
        if not Config.Items.RaceV3 then return end
        
        local raceLevel = ScriptStorage.PlayerData.RaceLevel or 1
        if raceLevel >= 3 then return nil end

        if SeaIndex == 3 then 
            return "TravelBackToSea2" 
        end
---------

    if SeaIndex ~= 2 then return end

    local currentRace = ""
    if LocalPlayer.Data and LocalPlayer.Data:FindFirstChild("Race") then
        currentRace = LocalPlayer.Data.Race.Value
    end

    local isTargetRace = (currentRace == "Mink" or currentRace == "Rabbit" or currentRace == "Human"
        or currentRace == "Skypiea" or currentRace == "Angel" or currentRace == "Fishman"
        or currentRace == "Shark" or currentRace == "Ghoul" or currentRace == "Cyborg")
    local raceLevel = ScriptStorage.PlayerData.RaceLevel or 1
    local beli = ScriptStorage.PlayerData.Beli or 0
    local frags = ScriptStorage.PlayerData.Fragments or 0

    if not isTargetRace then
        getgenv().YamiStatus.RaceNote = "Current race V3 needs a dedicated quest route"
        return nil
    end

    if raceLevel == 1 then
        if beli < 500000 then return "FarmBeli" end
        return "UpgradeV2"
    elseif raceLevel == 2 then
        if beli < 2000000 then return "FarmBeli" end
        return "UpgradeV3"
    end

    return nil
end)
function GetNearestChests() return KaitunNearestIndexedChest() end
FunctionsHandler.EvoRace:RegisterMethod("Start", function(State)
    if State == "TravelBackToSea2" then
            SetTask("MainTask", "Auto Race - Travelling back to Second Sea")
            Remotes.CommF_:InvokeServer("TravelDressrosa")
            task.wait(10)
            return
        end


    if State == "FarmBeli" then
        SetTask("MainTask", "Auto Race - Farming Beli")
        if FunctionsHandler.LevelFarm and FunctionsHandler.LevelFarm.Methods.Start then
            FunctionsHandler.LevelFarm.Methods.Start:Call()
        end
        return
    end

    if State == "FarmFrag" then
        SetTask("MainTask", "Auto Race - Farming Fragments")
        if FunctionsHandler.RaidController and FunctionsHandler.RaidController.Methods.Start then
            FunctionsHandler.RaidController.Methods.Start:Call()
        end
        return
    end

    if State == "Reroll" then
        SetTask("MainTask", "Auto Race - Rerolling Race")
        game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Reroll", "2")
        task.wait(1)
        if RefreshRace then RefreshRace() end
        return
    end

    if State == "UpgradeV2" then
        if SeaIndex ~= 2 then return end
        Upv2 = true
        if math.floor(game.Lighting.ClockTime) >= 18 or math.floor(game.Lighting.ClockTime) < 5 then
            else
            Hop.API("CursedCaptain" , 12 , 2)
            return true
        end

        Remotes.CommF_:InvokeServer('Alchemist', '1')
        Remotes.CommF_:InvokeServer('Alchemist', '2')

        for i = 1, 2, 1 do
            local Check1 = ScriptStorage.Tools['Flower ' .. i]
            local Check2 = Services.Workspace:FindFirstChild('Flower' .. i)

            if not Check1 then
                if Check2 and Check2.Transparency == 0 then
                    while not ScriptStorage.Tools['Flower ' .. i] do
                        task.wait()
                        TweenController.Create(Check2.CFrame + Vector3.new(0, math.random(-1, 2), 0))
                    end
                end
            end
        end

        if not ScriptStorage.Tools['Flower 3'] then
            CombatController.Attack('Swan Pirate')
        else
            if LocalPlayer.Character.HumanoidRootPart.CFrame.Y < 10000 then
                TweenController.Create(LocalPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 50, 0))
            end
            Remotes.CommF_:InvokeServer('Alchemist', '3')
        end
        Upv2 = false
        return true
    end

    if State == "UpgradeV3" then
        if SeaIndex ~= 2 then return end
        Upv3 = true
        game.ReplicatedStorage.Remotes.CommF_:InvokeServer('Wenlocktoad', '1')
        game.ReplicatedStorage.Remotes.CommF_:InvokeServer('Wenlocktoad', '2')
        Race = game.Players.LocalPlayer.Data.Race.Value
        if Race == 'Mink' or Race == 'Rabbit' then
            local TotalObtainedChests = 0
            while TotalObtainedChests <= 35 and Upv3 do
                local Chest = GetNearestChests()
                if not Chest then break end
                repeat
                    task.wait()
                    TweenController.Create(Chest.CFrame + Vector3.new(0, math.random(-2, 2), 0))
                until not Chest.CanTouch
                SetTask("SubTask", "Total Collected Chests: " .. TotalObtainedChests)
                TotalObtainedChests = TotalObtainedChests + 1
                task.wait(2)
            end
            Remotes.CommF_:InvokeServer('Wenlocktoad', '3')
        elseif Race == 'Skypiea' then
            local Enemy = GetSkyRacePlayer()
            if not Enemy then
                return Hop.A() or true
            end
            Remotes.CommF_:InvokeServer('EnablePvp')
            local StartTime2 = os.time()
            repeat
                task.wait()
                TweenController.Create(CaculateCircreDirection(Enemy.Character.HumanoidRootPart.CFrame) +
                Vector3.new(0, math.random(-35, 35), 0))
            if math.random(1, 20) == 1 then
                TweenController.Create(CaculateCircreDirection(Enemy.Character.HumanoidRootPart.CFrame) +
                    Vector3.new(0, math.random(300, 3005), 0))
                task.wait(math.random(2, 5) / 10)
            end
            if not ScriptStorage.Tools.Yama and ScriptStorage.Backpack.Yama then
                Remotes.CommF_:InvokeServer('LoadItem', 'Yama')
            end
            if CaculateDistance(Enemy.Character.HumanoidRootPart.CFrame) < 100 then
                CombatController.Attack(Enemy.Character.HumanoidRootPart.CFrame)
            end
        until os.time() - StartTime2 > 100 or SkipPlayer or not Enemy or not LocalPlayer or not Enemy.Character or
            not LocalPlayer.Character or not Enemy.Character:FindFirstChildOfClass('Humanoid') or
            not LocalPlayer.Character:FindFirstChildOfClass('Humanoid') or Enemy.Character.Humanoid.Health <= 0 or
            LocalPlayer.Character.Humanoid.Health <= 0
            SetTask("MainTask", "Auto Race - Upgrading")
            Remotes.CommF_:InvokeServer('Wenlocktoad', '3')
            SkipPlayer = false
        elseif Race == 'Fishman' then
            local SeaBeast
            if not SeaBeast then
                local Boat = GetPlayerBoat()
                if not Boat then
                    TweenController.Create(CFrame.new(-14, 10, 2955))
                    if CaculateDistance(CFrame.new(-14, 10, 2955)) < 10 then
                        Remotes.CommF_:InvokeServer('BuyBoat', 'PirateBrigade')
                    end
                elseif CaculateDistance(Boat.VehicleSeat.CFrame, CFrame.new(-67, 5, 4205)) > 500 then
                   Boat.VehicleSeat.CFrame = CFrame.new(-67, 5.5647872686386108, 4205)
                elseif CaculateDistance(Boat.VehicleSeat.CFrame) > 5 then
                    TweenController.Create(Boat.VehicleSeat.CFrame + Vector3.new(0, math.random(-1, 2), 0))
                end
            else
            if not ScriptStorage.Tools['Sharkman Karate'] then
                function getpos(npcname)
                    for i, v in game:GetService("ReplicatedStorage").NPCs:GetChildren() do
                        if v.Name == npcname then
                            return v.HumanoidRootPart.CFrame
                        end
                    end
                    for i, v in workspace.NPCs:GetChildren() do
                        if v.Name == npcname then
                            return v.HumanoidRootPart.CFrame
                        end
                    end
                end

                TweenController.Create((getpos("Sharkman Teacher")))
                repeat
                    wait()
                until game.Players.LocalPlayer:DistanceFromCharacter(getpos("Sharkman Teacher").Position) <= 30
                Remotes.CommF_:InvokeServer('BuySharkmanKarate')
            end

            repeat 
                task.wait()
                if SeaBeast.WorldPivot.Position.Y >= -179 then
                    TweenController.Create(SeaBeast.WorldPivot * CFrame.new(0, 300, 0))
                    LockAimPositionTo(SeaBeast.WorldPivot * CFrame.new(0, 300, 0))
                    for _, v in { 'Z', 'X', 'C' } do
                        SendKey(v)
                    end
                else
                    TweenController.Create(SeaBeast.WorldPivot * CFrame.new(0, 900, 0))
                end
            until not SeaBeast or not SeaBeast:FindFirstChild('Health') or SeaBeast.Health.Value <= 0
            Remotes.CommF_:InvokeServer('Wenlocktoad', '3')
        end
    elseif Race == 'Human' then
        local Bosses = { 'Diamond', 'Jeremy', 'Orbitus' }
        for i, v in Bosses do
            if not ScriptStorage.Enemies[v] then
                Hop.A()
            end
        end
        for i, v in Bosses do
            repeat
                wait()
                CombatController.Attack(v)
            until not ScriptStorage.Enemies[v] or not ScriptStorage.Enemies[v]:FindFirstChildOfClass('Humanoid') or
                ScriptStorage.Enemies[v].Humanoid.Health < 1
        end
        Remotes.CommF_:InvokeServer('Wenlocktoad', '3')
    end
    Upv3 = false
    return true
    end
end)
---------

    FunctionsHandler.BossesTask:RegisterMethod("Refresh", function()
        if IsInRaid and IsInRaid() then return false end
        if SeaIndex == 3 then
            -- 1. Ưu tiên TUYỆT ĐỐI cho: Dough King, rip_indra True Form, Tyrant of the Skies
            if CombatController and CombatController.FindTopPriorityBoss then
                local prioBoss, prioBossName = CombatController.FindTopPriorityBoss()
                if prioBoss then
                    return prioBoss
                end
            end

            -- 2. Ưu tiên TIẾP THEO: Cake Prince (khi KHÔNG có 3 boss trên)
            if CombatController and CombatController.FindCakePrince then
                local cpBoss, cpName = CombatController.FindCakePrince()
                if cpBoss then
                    return cpBoss
                end
            end

            -- 3. Chặn mọi boss ngoài lề ở Sea 3 (Stone, Island Empress, Soul Reaper, Captain Elephant, etc.)
            -- để không làm gián đoạn farm frag / farm kata!
            return nil
        end

        -- [KHÔNG BỎ QUEST DỞ DANG] ở Sea 1 và Sea 2:
        if ParseCurrentQuest and ParseCurrentQuest() then
            return nil
        end

        local allowedBosses
        if SeaIndex == 2 then
            allowedBosses = {
                ["Awakened Ice Admiral"] = true,
                ["Tide Keeper"] = true,
                ["Don Swan"] = true,
            }
        elseif SeaIndex == 1 then
            allowedBosses = {
                ["The Gorilla King"] = true,
                ["Bobby"] = true,
                ["The Saw"] = true,
                ["Yeti"] = true,
                ["Mob Leader"] = true,
                ["Vice Admiral"] = true,
                ["Warden"] = true,
                ["Chief Warden"] = true,
                ["Swan"] = true,
                ["Magma Admiral"] = true,
                ["Fishman Lord"] = true,
                ["Wysper"] = true,
                ["Thunder God"] = true,
                ["Cyborg"] = true,
                ["Saber Expert"] = true,
            }
        end

        local k
        for _, h in ipairs(BossesOrder) do
            -- Tuyệt đối bỏ qua Elite Boss (Deandre, Urban, Diablo) ở Sea 3 để không tranh quest
            if h == "Deandre" or h == "Urban" or h == "Diablo" then continue end
            if allowedBosses and not allowedBosses[h] then continue end

            local X = BossesOrderLevel[h]
            if ScriptStorage.PlayerData.Level >= X then
                local X = ScriptStorage.Enemies[h]
                if not X and CombatController and CombatController.FindEnemyByName then
                    X = CombatController.FindEnemyByName(h)
                end
                if X and X:IsDescendantOf(workspace) and X:FindFirstChildOfClass("Humanoid") and X.Humanoid.Health > 0 and X:FindFirstChild("HumanoidRootPart") and X.HumanoidRootPart.Position.Magnitude > 100 and X.HumanoidRootPart.Position.Y > -3500 then
                    k = X
                end
            end
        end
        if k and k:FindFirstChild("HumanoidRootPart") and (CaculateDistance(k.HumanoidRootPart.CFrame) < (SeaIndex == 2 and 3000 or 5000) or (BossesOrderWL[tostring(k)] and ScriptStorage.PlayerData.Level < MaxLevel)) then
            return k
        end
    end)
    FunctionsHandler.BossesTask:RegisterMethod('Start', function(k)
        if k then
            SetTask("MainTask", "Auto Farm Boss | Defeating " .. k.Name)
            CombatController.Attack(k, null, null, function() SpecialItems = nil end)
            SpecialItems = nil
        end
    end)
    FunctionsHandler.SpecialBossesTask:RegisterMethod('Refresh', function()
        if (FunctionsHandler.RaidController and FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland and FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call()) or (IsInRaid and IsInRaid()) then return false end
        local k
        for h, X in SpecialBossesOrder do
            if ScriptStorage.PlayerData.Level >= X then
                local X = ScriptStorage.Enemies[h]
                if X and X:FindFirstChildOfClass('Humanoid') and X.Humanoid.Health > 0 then k = X end
            end
        end
        return k
    end)
    FunctionsHandler.SpecialBossesTask:RegisterMethod('Start', function(k)
        if (FunctionsHandler.RaidController and FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland and FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call()) or (IsInRaid and IsInRaid()) then
            return
        end
        if k then
            SetTask('MainTask', "Auto Farm Boss | Defeating " .. k.Name)
            CombatController.Attack(tostring(k))
        end
    end)
     -- legend/mythic để dành cho Trevor, raid chỉ dùng trái thường
    NoRaidFruits = {
        ["Quake-Quake"] = true, ["Buddha-Buddha"] = true, ["Love-Love"] = true, ["Spider-Spider"] = true,
        ["Sound-Sound"] = false, ["Phoenix-Phoenix"] = true, ["Portal-Portal"] = true, ["Lightning-Lightning"] = true,
        ["Pain-Pain"] = true, ["Blizzard-Blizzard"] = true,
        ["Gravity-Gravity"] = true, ["Mammoth-Mammoth"] = true, ["T-Rex-T-Rex"] = true, ["Gas-Gas"] = true,
        ["Yeti-Yeti"] = true, ["Tiger-Tiger"] = true, ["Dough-Dough"] = true, ["Shadow-Shadow"] = true,
        ["Venom-Venom"] = true, ["Control-Control"] = true, ["Spirit-Spirit"] = true, ["Dragon-Dragon"] = true,
        ["Magnet-Magnet"] = true, ["Kitsune-Kitsune"] = true, ["Creation-Creation"] = true,
    }
    FunctionsHandler.RaidController:RegisterMethod('GetRaidableFruit', function()
        for _, item in pairs(GetInventoryItems()) do
            local base, rest = string.match(tostring(item.Name), "^(.-)%-(.+)$")
            if base and base == rest and not NoRaidFruits[item.Name] and not IsFruitReserved(item.Name) then
                return {Name = item.Name, Count = item.Count, ItemId = item.ItemId}
            end
        end
    end)
    -- Index timer labels once instead of allocating all PlayerGui descendants every bring/farm tick.
    function KaitunRaidTimerActive()
        local lp=game.Players.LocalPlayer
        local gui=lp and lp:FindFirstChild("PlayerGui")
        if not gui then return false end
        local env=getgenv()
        local index=env.__KaitunRaidTimerIndex
        if not index or index.Gui~=gui then
            if index then for _,connection in ipairs(index.Connections) do connection:Disconnect() end end
            index={Gui=gui,Labels=setmetatable({}, {__mode="k"}),Connections={},nextAt=0,active=false}
            env.__KaitunRaidTimerIndex=index
            local function add(object) if object:IsA("TextLabel") then index.Labels[object]=true end end
            index.Connections[1]=gui.DescendantAdded:Connect(add)
            index.Connections[2]=gui.DescendantRemoving:Connect(function(object) index.Labels[object]=nil end)
            for _,object in ipairs(gui:GetDescendants()) do add(object) end
        end
        if os.clock()<index.nextAt then return index.active end
        index.nextAt=os.clock()+.25
        index.active=false
        for label in pairs(index.Labels) do
            if label.Parent and label.Visible then
                local text = label.Text:gsub("<[^>]+>", "")
                local timerText = text:find("Time Left", 1, true) ~= nil
                local visible, ancestor, timerContainer = true, label, false
                while ancestor and ancestor ~= gui do
                    if ancestor.Name == "Timer" or ancestor.Name == "RaidTimer" then timerContainer = true end
                    if ancestor:IsA("GuiObject") and not ancestor.Visible then visible = false; break end
                    if ancestor:IsA("ScreenGui") and not ancestor.Enabled then visible = false; break end
                    ancestor = ancestor.Parent
                end
                if visible and (timerText or (timerContainer and text:match("%d+:%d%d"))) then
                    index.active = true; break
                end
            end
        end
        return index.active
    end
    function IsInRaid()
        -- Location markers survive completed raids; only the live timer owns a session.
        local active = KaitunRaidTimerActive()
        if not active and CombatController and CombatController.RaidIsland then
            CombatController.RaidIsland = nil
            CombatController.RaidCenter = nil
            CombatController.RaidMaxIsland = nil
            CombatController.RaidCommitAt = nil
            CombatController.RaidSawMobs = nil
            CombatController.RaidNilSince = nil
            CombatController._fixedAnchorPos = nil
            TweenController.StopMovement()
        end
        return active
    end
    getgenv().IsInRaid = IsInRaid

    FunctionsHandler.RaidController:RegisterMethod("GetCurrentRaidIsland", function()
        if not IsInRaid() then return nil end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return nil end
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local locs = origin and origin:FindFirstChild("Locations")
        local nearest, distance = nil, 3500
        if locs then
            for _, loc in ipairs(locs:GetChildren()) do
                if loc:IsA("BasePart") and loc.Name:match("^Island [1-5]$") then
                    local d = (root.Position - loc.Position).Magnitude
                    if d < distance then nearest, distance = loc, d end
                end
            end
        end
        return nearest
    end)
    function CheckSpecialMicrochip()
        return ScriptStorage.Tools["Special Microchip"]
    end
    FunctionsHandler.RaidController:RegisterMethod("RefreshRaidType", function()
        FunctionsHandler.RaidController:Set("CurrentChip", "Ice")
    end)
    -- Danh sach ten mob song tren dao raid hien tai (giong dump GetRaidMobNames)
    CombatController.GetRaidMobNames = CombatController.GetRaidMobNames or function()
        local seen, list = {}, {}
        local center = CombatController.RaidCenter and CombatController.RaidCenter.Position
        local lp = game.Players.LocalPlayer
        local myPos = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") and lp.Character.HumanoidRootPart.Position or nil
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            if m:IsA("Model") then
                local hum = m:FindFirstChildOfClass("Humanoid")
                local hrp = m:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health > 0 then
                    -- Quái thuộc đảo raid hiện tại (trong bán kính 800 studs quanh tâm đảo hoặc 600 studs quanh người chơi)
                    local inRange = (center and (hrp.Position - center).Magnitude <= 800)
                        or (not center and myPos and (hrp.Position - myPos).Magnitude <= 600)
                    if inRange then
                        if not seen[m.Name] then seen[m.Name] = true table.insert(list, m.Name) end
                    end
                end
            end
        end
        table.sort(list)
        return list
    end
    local function RaidIslandIndex(loc)
        return loc and tonumber(string.match(tostring(loc.Name), "Island (%d+)")) or nil
    end
    -- Tim dao KE TIEP (index = max+1, CHI TIEN khong lui, khong nhay coc).
    local FindSpawnedFruitInMap, FastServerHopFruit, IsFruitToolOver1M, HasFruitInInventory
    -- Sang doi du co mob hay khong; toi noi cho toi da 30s doi mob spawn.
    local function FindRaidIslandWithMobs(exclude)
        local ok, res = pcall(function()
        local maxR = CombatController.RaidMaxIsland or 0
        -- Khi vừa tới đảo mới, đợi tối đa 2s để server nạp quái. Nếu đã thấy quái hoặc quá 2s, sẵn sàng chuyển đảo ngay lập tức!
        if not CombatController.RaidSawMobs and os.time() - (CombatController.RaidCommitAt or 0) < 2 then
            return nil
        end
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local locFolder = origin and origin:FindFirstChild("Locations")
        if not locFolder then return nil end
        local want = maxR + 1
        local nearest, nearestDistance = nil, 3500
        for _, loc in ipairs(locFolder:GetChildren()) do
            local lpok, lpos = pcall(function() return loc.Position end)
            if lpok and lpos and RaidIslandIndex(loc) == want and (lpos - Vector3.new(0, 0, 0)).Magnitude > 7000 then
                local center = CombatController.RaidCenter
                local distance = center and (lpos - center.Position).Magnitude or math.huge
                if loc ~= exclude and distance < nearestDistance then
                    nearest, nearestDistance = loc, distance
                end
            end
        end
        return nearest
        end)
        if not ok then warn("[Raid] FindRaidIslandWithMobs loi: " .. tostring(res)) return nil end
        return res
    end
        local function RaidNeedsFragments(fragmentCount)
        if Config and Config.Fragments and (Config.Fragments.Enable or Config.Fragments.Max) then
            local maxFrag = tonumber(Config.Fragments.Max) or 5000
            if fragmentCount < maxFrag then return true end
        end
        local hasGodhuman = ScriptStorage.Tools['Godhuman'] or (ScriptStorage.Melees and (ScriptStorage.Melees['Godhuman'] or 0) > 0)
        if hasGodhuman and (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Level or 0) < MaxLevel then
            return false
        end
        if Config and Config.Items and Config.Items.GodHuman and not (ScriptStorage.Melees and ScriptStorage.Melees.Godhuman) then
            return fragmentCount < 5000
        end
        if Config and Config.Items and Config.Items.MM and ScriptStorage.Melees and ScriptStorage.Melees.Godhuman and Config.Fragments and Config.Fragments.Max and fragmentCount < Config.Fragments.Max then
            return true
        end
        -- Melee can frag mua style -> raid kiem frag cho melee
        local need = tonumber(getgenv().KaitunNeedFragAmount) or 0
        if need > 0 and fragmentCount < need then return true end
        return false
    end
    -- Kata dung chung: raid co chay de kiem frag khong (ke ca khi con trai raid)
    FunctionsHandler.RaidController:RegisterMethod("NeedsFragFarm", function()
        local h = ScriptStorage.PlayerData.Fragments or 0
        return RaidNeedsFragments(h)
    end)
    FunctionsHandler.RaidController:RegisterMethod("Refresh", function()
    if IsInRaid() then
        local currentRaidIsland = FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call()
        return currentRaidIsland or true
    end
    local lp = game.Players.LocalPlayer
    local data = lp and lp:FindFirstChild("Data")
    local k = (data and data:FindFirstChild("Level") and data.Level.Value) or (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Level) or 0
    local h = (data and data:FindFirstChild("Fragments") and data.Fragments.Value) or (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Fragments) or 0
    if k == 0 then return false end

    if k < 1300 or SeaIndex == 1 then return false end
    local currentRaidIsland = FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call()
    if currentRaidIsland then return currentRaidIsland end

    local farmFragMode = tostring((Config and Config.Hop and Config.Hop.FarmFrag) or "Fruit"):lower()
    if farmFragMode == "cakeprince" and SeaIndex == 3 and k >= 2000 then
        return false
    end

    local targetFragLimit = 2000
    if Config and Config.Fragments and (Config.Fragments.Enable or Config.Fragments.Max) then
        targetFragLimit = tonumber(Config.Fragments.Max) or 5000
    end
    if k < 1500 and h >= targetFragLimit then return false end

    if k < MaxLevel then
        if not RaidNeedsFragments(h) then return false end
    elseif k == MaxLevel then
        if not RaidNeedsFragments(h) then return false end
        if Config and Config.Items and Config.Items.MM then
            if not ScriptStorage.Backpack["Valkyrie Helm"] then return false end
            if not ScriptStorage.Backpack["Mirror Fractal"] then return false end
        end
    end

    local raidableFruit = FunctionsHandler.RaidController.Methods.GetRaidableFruit:Call()
    if raidableFruit then FunctionsHandler.RaidController:Set("CurrentProgressLevel", raidableFruit) end
    local hasChip = CheckSpecialMicrochip() or (lp.Backpack:FindFirstChild("Special Microchip") ~= nil) or (lp.Character and lp.Character:FindFirstChild("Special Microchip") ~= nil)

    local curBeli = (data and data:FindFirstChild("Beli") and data.Beli.Value) or (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Beli) or 0
    local isBeliOnCd = _G.BeliChipCooldown and os.time() < _G.BeliChipCooldown
    local canBuyChip = (not isBeliOnCd) and (curBeli >= 100000)

    -- Không có chip sẵn, không có trái raid, và không thể mua chip bằng Beli (hết tiền hoặc NPC đang cooldown)
    -- -> Kiểm tra trái < 1M trên map; nếu không có thì hop API "Fruit" để nhặt trái < 1M đi raid!
    if not hasChip and not raidableFruit and not canBuyChip then
        local mapFruit = FindSpawnedFruitInMap and FindSpawnedFruitInMap(function(tool)
            return not IsFruitToolOver1M(tool) and not HasFruitInInventory(tool)
        end)
        if not mapFruit and Config.Hop.Enabled ~= false and FastServerHopFruit then
            SetTask("MainTask", "Auto Raid | Hopping Fruit (<1M) for Chip")
            FastServerHopFruit()
        end
        return false
    end

    return raidableFruit or hasChip or canBuyChip
end)
    ---------
            FunctionsHandler.RaidController:RegisterMethod("Start", function()
        if not FunctionsHandler.RaidController:Get("CurrentChip") then
            FunctionsHandler.RaidController.Methods.RefreshRaidType:Call()
        end
        local k = FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call()
        RefreshInventory()
        FunctionsHandler.RaidController:Set("CurrentProgressLevel", nil)
        
        if IsInRaid() and not k then
            SetTask("MainTask", "Auto Raid - Waiting for current raid islands")
            return
        end
        if not IsInRaid() then
            if CombatController.RaidIsland then TweenController.StopMovement() end
            CombatController.RaidIsland = nil
            CombatController.RaidCenter = nil
            CombatController.RaidMaxIsland = nil
            CombatController.RaidCommitAt = nil
            CombatController.RaidSawMobs = nil
            CombatController.RaidNilSince = nil
            CombatController._fixedAnchorPos = nil
                        SetTask('MainTask', 'Auto Raid - Buying Chip - ' .. tostring(FunctionsHandler.RaidController:Get("CurrentChip")))
            local hasChip = ScriptStorage.Tools['Special Microchip'] or (LocalPlayer.Backpack:FindFirstChild("Special Microchip") ~= nil) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Special Microchip") ~= nil)
            if not hasChip then
                local h = FunctionsHandler.RaidController.Methods.GetRaidableFruit:Call()
                if not h then
                    local lp = game.Players.LocalPlayer
                    local data = lp and lp:FindFirstChild("Data")
                    local curBeli = (data and data:FindFirstChild("Beli") and data.Beli.Value) or (ScriptStorage.PlayerData and ScriptStorage.PlayerData.Beli) or 0
                    local isBeliOnCd = _G.BeliChipCooldown and os.time() < _G.BeliChipCooldown

                    if curBeli >= 100000 and not isBeliOnCd then
                        pcall(function()
                            Remotes.CommF_:InvokeServer("RaidsNpc", 'Select', FunctionsHandler.RaidController:Get("CurrentChip") or "Flame")
                        end)
                        task.wait(1)
                        RefreshInventory()
                    end

                    local boughtChip = ScriptStorage.Tools['Special Microchip'] or (LocalPlayer.Backpack:FindFirstChild("Special Microchip") ~= nil) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Special Microchip") ~= nil)
                    if not boughtChip then
                        -- Mua thất bại (hết tiền hoặc NPC đang trong thời gian cooldown 2 giờ của game)
                        -- Đặt cooldown 3 phút trước khi thử lại mua bằng Beli để canBuyChip trả về false, nhường LevelFarm cày cấp & tiền
                        _G.BeliChipCooldown = os.time() + 180
                        warn("[RaidController] Khong co trai va khong the mua chip bang Beli -> Chuyen quyen sang LevelFarm")
                        return
                    end
                else
                    ReserveFruit(h.Name, 30)
                    pcall(function()
                        Remotes.CommF_:InvokeServer('LoadFruit', h.Name)
                        if not EquipFruitById(h.Name, 5) then return end
                        Remotes.CommF_:InvokeServer("RaidsNpc", 'Select', FunctionsHandler.RaidController:Get("CurrentChip"))
                        task.wait(2)
                    end)
                    ReleaseFruit(h.Name)
                    RefreshInventory()
                end
            end

            local targetIslandName = ({nil, 'CircleIsland', "Boat Castle"})[SeaIndex]
            local targetIsland = workspace.Map:FindFirstChild(targetIslandName)
            local rs2 = targetIsland and targetIsland:FindFirstChild('RaidSummon2')
            local raidButton = rs2 and rs2:FindFirstChild('Button') and rs2.Button:FindFirstChild('Main')
            local cd = raidButton and raidButton:FindFirstChild("ClickDetector")

            if not cd then
                local loadCF = (SeaIndex == 2 and CFrame.new(-6438.735, 250.645, -4501.506)) or CFrame.new(-5500, 314, -2855)
                SetTask("MainTask", "Auto Raid - Loading Raid Summon")
                TweenController.Create(loadCF)
                task.wait(0.5)
                return
            end

            TweenController.StopMovement()
            pcall(function()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum:UnequipTools() end
            end)
            task.wait(0.15)

            local function pressRaidButton()
                local isl = workspace.Map:FindFirstChild(targetIslandName)
                local r2 = isl and isl:FindFirstChild('RaidSummon2')
                local btn = r2 and r2:FindFirstChild('Button') and r2.Button:FindFirstChild('Main')
                local clickDet = btn and btn:FindFirstChild("ClickDetector")
                if not clickDet then return false end
                pcall(function()
                    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if hum then hum:UnequipTools() end
                end)
                local oldDist = clickDet.MaxActivationDistance
                clickDet.MaxActivationDistance = math.huge
                pcall(fireclickdetector, clickDet)
                task.wait(0.1)
                clickDet.MaxActivationDistance = oldDist
                return true
            end

            pressRaidButton()
            local waitStart = os.clock()
            local lastPress = os.clock()
            SetTask("MainTask", "Auto Raid - Waiting Until Raid Is Started")
            repeat
                task.wait(0.25)
                if os.clock() - lastPress >= 2 and not KaitunRaidTimerActive() then
                    lastPress = os.clock()
                    pressRaidButton()
                end
            until KaitunRaidTimerActive() or os.clock() - waitStart > 15
            if not KaitunRaidTimerActive() then
                SetTask("MainTask", "Auto Raid - Start timed out; retrying at summon")
            end
            LastRaidAlert = 0
            LastRaidAlert2 = 0
        else
            CombatController.RaidNilSince = nil
            SetTask('MainTask', "Auto Raid | " .. k.Name .. " /5")
            local cframe = CFrame.new(k.Position)
            local myPos = nil
            pcall(function()
                local lp = game.Players.LocalPlayer
                local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if hrp then myPos = hrp.Position end
            end)
            -- COMMIT dao + CHI TIEN (1->2->3->4->5, khong bao gio lui) + DOI SPAWN:
            -- dang bay thi GIU BAY toi committed; toi noi moi danh gia; dao moi cho doi mob spawn.
            local committed = CombatController.RaidIsland
            local validCommit = committed and committed.Parent and CombatController.RaidCenter
            local arrived = validCommit and myPos and (myPos - CombatController.RaidCenter.Position).Magnitude <= 300
            if not validCommit then
                CombatController.RaidCenter = cframe
                CombatController.RaidIsland = k
                CombatController.RaidMaxIsland = RaidIslandIndex(k) or 0
                CombatController.RaidCommitAt = os.time()
                CombatController.RaidSawMobs = false
            elseif not arrived then
                TweenController.Create(CombatController.RaidCenter + Vector3.new(0, 30, 0))
            end
            if arrived or not validCommit then
                local mobNames = CombatController.GetRaidMobNames and CombatController.GetRaidMobNames() or {}
                if #mobNames > 0 then
                    getgenv().KaitunRaidDbgAt = getgenv().KaitunRaidDbgAt or 0
                    if os.clock() - getgenv().KaitunRaidDbgAt > 10 then
                        getgenv().KaitunRaidDbgAt = os.clock()
                        warn("[Raid] island=" .. tostring(k and k.Name) .. " mobs=" .. tostring(#mobNames) .. " (" .. table.concat(mobNames, ",") .. ")")
                    end
                    CombatController.RaidSawMobs = true
                    -- Giữ vững vị trí lơ lửng trên tâm đảo (cframe + Vector3.new(0, 30, 0)), TUYỆT ĐỐI KHÔNG tween chạy ra quái
                    CombatController._fixedAnchorPos = (CombatController.RaidCenter and CombatController.RaidCenter.Position) or cframe.Position
                    CombatController.Attack(mobNames)
                    -- Attack hợp lệ theo CombatController
                else
                    -- Het mob dao hien tai: sang dao MOI (con mob) thay vi ve dao cu
                    local nextIsland = FindRaidIslandWithMobs(k)
                    getgenv().KaitunRaidDbgAt = getgenv().KaitunRaidDbgAt or 0
                    if os.clock() - getgenv().KaitunRaidDbgAt > 10 then
                        getgenv().KaitunRaidDbgAt = os.clock()
                        warn("[Raid] island=" .. tostring(k and k.Name) .. " mobs=0 next=" .. tostring(nextIsland and nextIsland.Name))
                    end
                    if nextIsland then
                        SetTask('MainTask', "Auto Raid | Sang dao moi: " .. nextIsland.Name)
                        CombatController.RaidCenter = CFrame.new(nextIsland.Position)
                        CombatController.RaidIsland = nextIsland
                        CombatController.RaidMaxIsland = math.max(CombatController.RaidMaxIsland or 0, RaidIslandIndex(nextIsland) or 0)
                        CombatController.RaidCommitAt = os.time()
                        CombatController.RaidSawMobs = false
                        TweenController.Create(CFrame.new(nextIsland.Position) + Vector3.new(0, 30, 0))
                    else
                        -- Đảo hiện tại chưa spawn quái hoặc đang chuyển wave: Giữ vững vị trí tâm đảo (KHÔNG tween chạy lung tung)
                        TweenController.Create((CombatController.RaidCenter or cframe) + Vector3.new(0, 30, 0))
                    end
                end
            end
        end
    end)

    FunctionsHandler.UtillyItemsActivitation:RegisterMethod('Refresh', function()
        local canDoMeleeNow = false
        if SeaIndex == 3 then
            local liveBeli = (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Beli") and LocalPlayer.Data.Beli.Value) or ScriptStorage.PlayerData.Beli or 0
            local liveFrags = (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Fragments") and LocalPlayer.Data.Fragments.Value) or ScriptStorage.PlayerData.Fragments or 0
            local electroMas = (GetTrueMastery and GetTrueMastery("Electro")) or ScriptStorage.Melees["Electro"] or ScriptStorage.Melees["Electric"] or 0
            local hasElectricClaw = ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0
            if electroMas >= 400 and liveBeli >= 3000000 and liveFrags >= 5000 and not hasElectricClaw then
                canDoMeleeNow = true
            end
        end
        if not canDoMeleeNow and (os.time() - timeee < 5) then return end
        if Upv3 or Upv2 then return end
        if not SpecialItems then
            SpecialItems = {}
            local k = {}
            IceAdmiralPassed = true
            if not ScriptStorage.Backpack.Rengoku then
                table.insert(SpecialItems, "Hidden Key")
                IceAdmiralPassed = false
            end
            print(3)
            if SeaIndex == 2 and Services.Workspace.Map.IceCastle.Hall.LibraryDoor:FindFirstChild("PhoeyuDoor") then
                table.insert(SpecialItems, 'Library Key')
                IceAdmiralPassed = false
            end
            print(4)
            if IceAdmiralPassed then table.insert(k, 'Awakened Ice Admiral') end
            print(5)
            local h = nil
            if SeaIndex == 2 and not ScriptStorage.Melees['Sharkman Karate'] then
                pcall(function() h = Remotes.CommF_:InvokeServer("BuySharkmanKarate", true) end)
            end
            print(6)
            SharkmanPassed = typeof(h) == 'string'
            if typeof(h) == "string" then
                table.insert(SpecialItems, 'Water Key')
            else
                TidePassed = true
                table.insert(k, 'Tide Keeper')
            end
            print(7)
            if not ScriptStorage.Backpack.Yama then
                print("Elite")
                table.insert(k, "Deandre")
                table.insert(k, 'Urban')
                table.insert(k, 'Diablo')
            end
            print(8)
            local function h()
                local X = {}
                for w, w in BossesOrder do
                    local D = true
                    for y, y in k do if y == w then D = false end end
                    if D then table.insert(X, w) end
                end
                local k = #X
                for w = 1, k - 1 do
                    for D = 1, k - w do
                        local k = key and tostring(X[D][key]):lower() or tostring(X[D]):lower()
                        local w = key and tostring(X[D + 1][key]):lower() or tostring(X[D + 1]):lower()
                        if k > w then X[D], X[D + 1] = X[D + 1], X[D] end
                    end
                end
                return X
            end
            print(9)
            BossesOrder = h()
            if SeaIndex == 2 and FunctionsHandler.Trevor and FunctionsHandler.Trevor.Get and FunctionsHandler.Trevor:Get("IsCompleted") and not Storage:Get('SwanDefeated') then
                print("Added Don Swan to boss orser list")
                BossesOrderLevel["Don Swan"] = 1100
                print(ScriptStorage.PlayerData.Level, ScriptStorage.Enemies["Don Swan"])
                -- KHÔNG hop ở đây vì boss Don Swan trong phòng kín, StreamingEnabled không replicate nếu đứng xa.
                -- Việc check Don Swan và hop đã được xử lý chuẩn xác bên trong ThirdSeaPuzzle khi người chơi đã vào tận trong phòng boss!
            end
        end
        for k, k in SpecialItems do
            if ScriptStorage.Tools[k] then
                FunctionsHandler.UtillyItemsActivitation:Set('CurrentProgressLevel', k)
                return k
            end
        end
        local liveBeli = (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Beli") and LocalPlayer.Data.Beli.Value) or ScriptStorage.PlayerData.Beli or 0
        local liveFrags = (LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Fragments") and LocalPlayer.Data.Fragments.Value) or ScriptStorage.PlayerData.Fragments or 0

        -- Đồng bộ mastery nếu chưa có Electro >= 400
        if not ScriptStorage.Melees["Electro"] or ScriptStorage.Melees["Electro"] < 400 then
            pcall(SyncMeleeMasteryFromInventory)
        end
        local electroMas = (GetTrueMastery and GetTrueMastery("Electro")) or ScriptStorage.Melees["Electro"] or ScriptStorage.Melees["Electric"] or 0
        if electroMas < 400 and GetServerMasteryByName then
            local sv = GetServerMasteryByName("Electro") or 0
            if sv > electroMas then
                electroMas = sv
                ScriptStorage.Melees["Electro"] = sv
            end
        end

        local hasElectricClaw = ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0
        if not hasElectricClaw and GetServerMasteryByName then
            local eClawMas = GetServerMasteryByName("Electric Claw")
            if eClawMas and eClawMas > 0 then
                ScriptStorage.Melees['Electric Claw'] = eClawMas
                hasElectricClaw = true
            end
        end

        if SeaIndex == 3 and electroMas >= 400 and liveBeli >= 3000000 and liveFrags >= 5000 and not hasElectricClaw then
            FunctionsHandler.UtillyItemsActivitation:Set('CurrentProgressLevel', "Previous Hero")
            return 'Previous Hero'
        end
        if ScriptStorage.Tools["Red Key"] then
            FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", "Red Key")
            return 'Red Key'
        end
        if ScriptStorage.Tools['Hallow Essence'] then
            FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", 'Soul Reaper Spawner')
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Hallow Essence")
            return "Soul Reaper Spawner"
        end
        if ScriptStorage.Tools['Fire Essence'] then
            FunctionsHandler.UtillyItemsActivitation:Set('CurrentProgressLevel', "Uzoth")
            return 'Uzoth'
        end
    end)
    FunctionsHandler.UtillyItemsActivitation:RegisterMethod('Start', function(forcedTask)
        local k = forcedTask or FunctionsHandler.UtillyItemsActivitation:Get("CurrentProgressLevel")
        if not k then return end
        FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", k)
        if k == 'Hidden Key' then
            Remotes.CommF_:InvokeServer("OpenRengoku")
        elseif k == 'Water Key' then
            _G.ActiveMeleeQuest = "Sharkman Karate"
            if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
            pcall(function() if J and J.AbandonQuest then J.AbandonQuest() end Remotes.CommF_:InvokeServer("AbandonQuest") end)
            SetTask("MainTask", "Sharkman Karate | Submitting Water Key")
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Water Key")
            Remotes.CommF_:InvokeServer("BuySharkmanKarate", true)
            Remotes.CommF_:InvokeServer("BuySharkmanKarate")
            task.wait(0.8)
            RefreshInventory()
            _G.ActiveMeleeQuest = nil
        elseif k == "Library Key" then
            _G.ActiveMeleeQuest = "Death Step"
            if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
            pcall(function() if J and J.AbandonQuest then J.AbandonQuest() end Remotes.CommF_:InvokeServer("AbandonQuest") end)
            SetTask("MainTask", "Death Step | Unlocking Library Door")
            Remotes.CommF_:InvokeServer("OpenLibrary")
            pcall(function()
                if Services.Workspace.Map:FindFirstChild("IceCastle") and Services.Workspace.Map.IceCastle:FindFirstChild("Hall") and Services.Workspace.Map.IceCastle.Hall:FindFirstChild("LibraryDoor") and Services.Workspace.Map.IceCastle.Hall.LibraryDoor:FindFirstChild("PhoeyuDoor") then
                    Services.Workspace.Map.IceCastle.Hall.LibraryDoor.PhoeyuDoor:Destroy()
                end
            end)
            task.wait(0.5)
            _G.ActiveMeleeQuest = nil
        elseif k == "Red Key" then
            alert('Red Key', "Submitting red key to the scienctist.")
            Remotes.CommF_:InvokeServer('CakeScientist', "Check")
            ScriptStorage.Tools["Red Key"]:Destroy()
        ---------
        elseif k == 'Previous Hero' then
            _G.ActiveMeleeQuest = "Electric Claw"
            if CombatController and CombatController.StopCombat then
                CombatController.StopCombat()
            end
            -- Hủy quest quái nếu có để không bị vướng tiến trình
            pcall(function()
                if J and J.AbandonQuest then J.AbandonQuest() end
                Remotes.CommF_:InvokeServer("AbandonQuest")
            end)

            SetTask("MainTask", "Electric Claw Quest | Running to Previous Hero")
            local prevHero = GetMeleeNPC("ElectricClaw")
            local heroCF = prevHero and GetNPCPosition(prevHero) or CFrame.new(-10375.4, 331.7, -10134.4)
            local distToHero = CaculateDistance(heroCF)
            local toHeroDeadline = tick() + math.max(60, distToHero / 180)
            while CaculateDistance(heroCF) > 25 and tick() < toHeroDeadline do
                if _G.Stop then _G.ActiveMeleeQuest = nil return end
                TweenController.Create(heroCF)
                task.wait(0.2)
            end

            if CaculateDistance(heroCF) > 25 then
                _G.ActiveMeleeQuest = nil
                return
            end

            -- BƯỚC 1: Thử mua luôn (nếu quest 30s đã làm xong trước đó rồi thì mua thẳng!)
            SetTask("MainTask", "Electric Claw | Mua võ...")
            pcall(function() Remotes.CommF_:InvokeServer("BuyElectricClaw") end)
            task.wait(0.5)
            RefreshInventory()
            if ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0 then
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Electric Claw')
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Melee')
                _G.ActiveMeleeQuest = nil
                return
            end

            -- BƯỚC 2: Kiểm tra trạng thái quest
            local questStatus = nil
            pcall(function() questStatus = Remotes.CommF_:InvokeServer("BuyElectricClaw", true) end)
            print("[Electric Claw] Buy check status:", questStatus)
            -- 1: Đã có võ, 2/3/0: Đã xong quest chỉ cần đủ tiền mua lại
            if questStatus == 1 or questStatus == 2 or questStatus == 3 or questStatus == 0 then
                pcall(function() Remotes.CommF_:InvokeServer("BuyElectricClaw") end)
                task.wait(0.5)
                RefreshInventory()
                if ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0 then
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Electric Claw')
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Melee')
                end
                _G.ActiveMeleeQuest = nil
                return
            end

            -- BƯỚC 3: Nếu thực sự chưa bao giờ làm quest 30s (status == 4 hoặc 'Nah.') -> Chạy quest 30s
            SetTask("MainTask", "Electric Claw Quest | Bắt đầu chạy 30s tới Mansion")
            Remotes.CommF_:InvokeServer('BuyElectricClaw', "Start")
            task.wait(0.4)

            SetTask("MainTask", "Electric Claw Quest | Running to Mansion")
            local mansionDoorCF = CFrame.new(-12463.874, 374.914, -7523.773)
            local mansionCF = CFrame.new(-12548.0, 332.378, -7617.0)
            local startT = tick()
            while CaculateDistance(mansionCF) > 25 and (tick() - startT < 26) do
                if _G.Stop then _G.ActiveMeleeQuest = nil return end
                TweenController.Create(mansionCF)
                task.wait(0.1)
            end
            pcall(function()
                TweenController.Create(mansionDoorCF)
            end)
            task.wait(0.8)

            SetTask("MainTask", "Electric Claw Quest | Returning to Previous Hero")
            local retDeadline = tick() + 60
            while CaculateDistance(heroCF) > 25 and tick() < retDeadline do
                if _G.Stop then _G.ActiveMeleeQuest = nil return end
                TweenController.Create(heroCF)
                task.wait(0.2)
            end

            SetTask("MainTask", "Electric Claw Quest | Purchasing Electric Claw")
            pcall(function()
                Remotes.CommF_:InvokeServer("BuyElectricClaw")
            end)
            task.wait(1)
            RefreshInventory()
            if ScriptStorage.Tools['Electric Claw'] or (ScriptStorage.Melees['Electric Claw'] or 0) > 0 then
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Electric Claw')
                FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call('Melee')
            end
            _G.ActiveMeleeQuest = nil
        elseif k == "Uzoth" then
            _G.ActiveMeleeQuest = "Dragon Talon"
            if CombatController and CombatController.StopCombat then CombatController.StopCombat() end
            pcall(function() if J and J.AbandonQuest then J.AbandonQuest() end Remotes.CommF_:InvokeServer("AbandonQuest") end)
            SetTask("MainTask", "Dragon Talon | Submitting Fire Essence")
            print('Use Fire Essence')
            Remotes.CommF_:InvokeServer("BuyDragonTalon", true)
            Remotes.CommF_:InvokeServer('BuyDragonTalon')
            IsFireEssenceGave = true
            Report("Fire Essence Used")
            task.wait(0.8)
            RefreshInventory()
            _G.ActiveMeleeQuest = nil
                elseif k == "Soul Reaper Spawner" then
            print("Use Hallow Essence")
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Hallow Essence")
            if CaculateDistance(workspace.Map["Haunted Castle"].Summoner.Detection.CFrame) < 100 then SpecialItems = nil end
            TweenController.Create(workspace.Map["Haunted Castle"].Summoner.Detection.CFrame)
        end

    end)
local LEGENDARY = {
    "Quake-Quake", "Buddha-Buddha", "Love-Love", "Spider-Spider",
    "Sound-Sound", "Phoenix-Phoenix", "Portal-Portal", "Rumble-Rumble",
    "Pain-Pain", "Blizzard-Blizzard", "Lightning-Lightning", "Lighting-Lightning", "Magnet-Magnet"
}

local MYTHICAL = {
    "Gravity-Gravity", "Mammoth-Mammoth", "T-Rex-T-Rex", "Gas-Gas",
    "Yeti-Yeti", "Tiger-Tiger", "Dough-Dough", "Shadow-Shadow",
    "Venom-Venom", "Control-Control", "Spirit-Spirit", "Dragon-Dragon",
    "Leopard-Leopard", "Kitsune-Kitsune", "Creation-Creation"
}

local VALID_FRUITS = {}
local VALID_BASE_FRUITS = {}
for _, v in pairs(LEGENDARY) do
    VALID_FRUITS[v] = "Legendary"
    VALID_BASE_FRUITS[v:match("^(.-)%-%1$") or v] = "Legendary"
end
for _, v in pairs(MYTHICAL) do
    VALID_FRUITS[v] = "Mythical"
    VALID_BASE_FRUITS[v:match("^(.-)%-%1$") or v] = "Mythical"
end

local function GetValidFruitsInStorage()
    local haveFruit = {}
    local inventory = GetInventoryItems()
    for _, item in pairs(inventory) do
        if VALID_FRUITS[item.Name] and not IsFruitReserved(item.Name) then
            table.insert(haveFruit, {
                Name = item.Name,
                Rarity = VALID_FRUITS[item.Name],
                Count = item.Count,
                ItemId = item.ItemId,
            })
        end
    end
    return haveFruit
end

    local function GetFruitToolInInventory()
        local char = LocalPlayer.Character
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if char then
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") and string.find(t.Name, "Fruit") then
                    return t, true
                end
            end
        end
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and string.find(t.Name, "Fruit") then
                    return t, false
                end
            end
        end
        return nil
    end

    local function GetFruitBaseName(toolOrName)
        local name = typeof(toolOrName) == "Instance" and (GetFruitId(toolOrName) or toolOrName.Name) or tostring(toolOrName or "")
        return name:match("^(.-)%-%1$") or name:gsub("%s+Fruit$", "")
    end

    IsFruitToolOver1M = function(tool)
        if not tool then return false end
        local fid = GetFruitId(tool)
        if fid and VALID_FRUITS[fid] then return true end
        local base = GetFruitBaseName(tool)
        return VALID_BASE_FRUITS[base] ~= nil
    end

    HasFruitInInventory = function(tool)
        if not tool then return false end
        local fid = GetFruitId(tool)
        local base = GetFruitBaseName(tool)
        for _, item in ipairs(GetInventoryItems()) do
            local itemBase = GetFruitBaseName(item.Name)
            if (tonumber(item.Count) or 0) > 0 and ((fid and item.Name == fid) or itemBase == base) then
                return true
            end
        end
        for _, container in ipairs({LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character}) do
            if container then
                for _, held in ipairs(container:GetChildren()) do
                    if held:IsA("Tool") and held.Name:find("Fruit", 1, true) then
                        local heldId = GetFruitId(held)
                        if (fid and heldId == fid) or GetFruitBaseName(held) == base then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    FindSpawnedFruitInMap = function(filterFn)
        for tool in pairs(KaitunWorldIndex().Fruits) do
            local handle=tool.Parent and tool:FindFirstChild("Handle")
            if handle and tool.Name:find("Fruit",1,true) then
                local isChar=false
                local current=tool.Parent
                while current and current~=workspace do
                    if game.Players:GetPlayerFromCharacter(current) or (current.Parent and current.Parent.Name=="Enemies") then
                        isChar=true;break
                    end
                    current=current.Parent
                end
                if current==workspace and not isChar and (not filterFn or filterFn(tool)) then return tool,handle.CFrame end
            end
        end
    end

    local _lastFruitHopTick = 0
    FastServerHopFruit = function()
        if Config.Hop.Enabled == false then return false end
        if tick() - _lastFruitHopTick < 8 then return false end
        _lastFruitHopTick = tick()

        -- Uu tien 1: Hop truc tiep qua API Kurinian "fruit" (https://deobffngu.kurinian-hub.xyz/api/bloxfruit/fruit)
        if Hop and Hop.API then
            local apiOk, hopped = pcall(function()
                return Hop.API("fruit", 11, 10)
            end)
            if apiOk and hopped then return true end
        end

        -- Uu tien 2: Fallback request danh sach server Sea 2
        local reqFunc = (syn and syn.request) or request or (http and http.request) or http_request
        if reqFunc then
            local ok, res = pcall(reqFunc, {
                Url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100",
                Method = "GET"
            })
            if ok and res and res.StatusCode == 200 then
                local decoded = HttpService:JSONDecode(res.Body)
                if decoded and decoded.data and #decoded.data > 0 then
                    local candidates = {}
                    for _, s in ipairs(decoded.data) do
                        if s.playing and s.playing > 0 and s.playing < 11 and s.id ~= game.JobId then
                            table.insert(candidates, s)
                        end
                    end
                    if #candidates > 0 then
                        local target = candidates[math.random(1, #candidates)]
                        pcall(function()
                            game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer("teleport", target.id)
                        end)
                        task.wait(2)
                        pcall(function()
                            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, target.id, LocalPlayer)
                        end)
                        return true
                    end
                end
            end
        end
        if Hop and Hop.A then return Hop.A(10) end
        return false
    end

    local function HasTrevorAccess(unlockables)
        if type(unlockables) ~= "table" then return false end
        for _, key in ipairs({"FlamingoAccess", "FlamingoAcces"}) do
            local value = unlockables[key]
            if value == true or value == 1 or value == "1" or value == "true" then return true end
        end
        return false
    end

    FunctionsHandler.Trevor:RegisterMethod('GetFruit', function()
        local haveFruit = GetValidFruitsInStorage()
        if #haveFruit == 0 then return end
        for _, fruit in ipairs(haveFruit) do
            if fruit.Rarity == "Legendary" then return fruit end
        end
        return haveFruit[1]
    end)

    FunctionsHandler.Trevor:RegisterMethod('Refresh', function()
        if ScriptStorage.PlayerData.Level < 1100 or SeaIndex ~= 2 then return end
        if FunctionsHandler.Trevor:Get('IsCompleted') then return end
        local t3 = Remotes.CommF_:InvokeServer("TalkTrevor", "3")
        if tonumber(t3) == 0 then
            FunctionsHandler.Trevor:Set('IsCompleted', true)
            return
        end
        local ok, unlockables = pcall(function()
            return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetUnlockables")
        end)
        if ok and typeof(unlockables) == "table" and HasTrevorAccess(unlockables) then
            FunctionsHandler.Trevor:Set('IsCompleted', true)
            return
        end

        -- 1. Kiem tra xem tren nguoi (Backpack/Character) da co san trai >= 1M chua
        local heldTool, inChar = GetFruitToolInInventory()
        if heldTool and IsFruitToolOver1M(heldTool) then
            return { Mode = "FeedHeld", Tool = heldTool, InChar = inChar }
        end

        -- 2. Kiem tra xem trong ruong (ItemReplication storage) co trai >= 1M khong
        local fruit = FunctionsHandler.Trevor.Methods.GetFruit:Call()
        if fruit then
            FunctionsHandler.Trevor:Set('Fruit', fruit)
            FunctionsHandler.Trevor:Set('IsCompleted', false)
            TrevorDebounce = os.time()
            return { Mode = "FeedStorage", Fruit = fruit }
        end

        -- 3. Thu quay Gacha bang remote moi neu du tien va het cooldown
        pcall(function()
            local GachaClient = require(game.ReplicatedStorage.Controllers.GachaClient)
            local check = GachaClient.CheckGachaAsync("ZiolesGacha", "Blox Fruit Gacha")
            if check and check.RequirementsMet then
                local v5, v6 = GachaClient.PurchaseGachaAsync("ZiolesGacha")
                if v5 then
                    task.wait(1)
                    local newTool = GetFruitToolInInventory()
                    if newTool and not IsFruitToolOver1M(newTool) then
                        StoreLooseFruits()
                    end
                end
            end
        end)

        -- Kiem tra lai sau khi roll Gacha
        heldTool, inChar = GetFruitToolInInventory()
        if heldTool and IsFruitToolOver1M(heldTool) then
            return { Mode = "FeedHeld", Tool = heldTool, InChar = inChar }
        end
        fruit = FunctionsHandler.Trevor.Methods.GetFruit:Call()
        if fruit then
            return { Mode = "FeedStorage", Fruit = fruit }
        end

        -- 4. KICH HOAT AUTO FRUIT SNIPER HOP (Neu Level >= 1500 ma chua mo cua Trevor)
        if ScriptStorage.PlayerData.Level >= 1500 then
            return { Mode = "FruitSniper" }
        end

        return nil
    end)

FunctionsHandler.Trevor:RegisterMethod("Start", function(arg)
    if type(arg) == "table" and arg.Mode == "FeedHeld" then
        SetTask("MainTask", "Trevor | Feeding >= 1M Fruit: " .. tostring(arg.Tool.Name))
        if not arg.InChar and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character.Humanoid:EquipTool(arg.Tool)
            task.wait(0.5)
        end
        Remotes.CommF_:InvokeServer('TalkTrevor', '1')
        Remotes.CommF_:InvokeServer('TalkTrevor', "2")
        local result = Remotes.CommF_:InvokeServer("TalkTrevor", "3")
        task.wait(1)
        if tonumber(result) == 0 then
            FunctionsHandler.Trevor:Set('IsCompleted', true)
            alert('[ Trevor ]', "Da nap thanh cong trai cho Trevor! FlamingoAccess da mo!")
        end
        return
    elseif type(arg) == "table" and arg.Mode == "FeedStorage" then
        local fruit = arg.Fruit
        alert('[ Trevor ]', "Dung trai tu kho: " .. fruit.Name .. " (" .. tostring(VALID_FRUITS[fruit.Name]) .. ")")
        FunctionsHandler.Trevor:Set('Fruit', nil)
        ReserveFruit(fruit.Name, 45)
        local result
        local ok = pcall(function()
            Remotes.CommF_:InvokeServer('LoadFruit', fruit.Name)
            if not EquipFruitById(fruit.Name, 6) then
                alert('[ Trevor ]', "Khong lay duoc " .. fruit.Name .. " ra kho, thu lai sau")
                return
            end
            Remotes.CommF_:InvokeServer('TalkTrevor', '1')
            Remotes.CommF_:InvokeServer('TalkTrevor', "2")
            result = Remotes.CommF_:InvokeServer("TalkTrevor", "3")
            task.wait(1)
        end)
        ReleaseFruit(fruit.Name)
        if ok and tonumber(result) == 0 then
            FunctionsHandler.Trevor:Set('IsCompleted', true)
            alert('[ Trevor ]', "Da nap thanh cong trai cho Trevor! FlamingoAccess da mo!")
        end
        RefreshInventory()
        return
    elseif type(arg) == "table" and arg.Mode == "FruitSniper" then
        -- Quet toan map xem co trai roi khong
        local spawnedFruit, fruitCF = FindSpawnedFruitInMap()
        if spawnedFruit and fruitCF then
            SetTask("MainTask", "Fruit Sniper | Found " .. spawnedFruit.Name .. " | Flying to pick up...")
            TweenController.Create(fruitCF)
            if CaculateDistance(fruitCF) < 15 then
                task.wait(1)
                local pickedTool = GetFruitToolInInventory()
                if pickedTool then
                    if IsFruitToolOver1M(pickedTool) then
                        alert('[ Fruit Sniper ]', "Da nhat duoc trai >= 1M: " .. pickedTool.Name .. "! Dang nap Trevor...")
                        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                            LocalPlayer.Character.Humanoid:EquipTool(pickedTool)
                            task.wait(0.5)
                        end
                        Remotes.CommF_:InvokeServer('TalkTrevor', '1')
                        Remotes.CommF_:InvokeServer('TalkTrevor', "2")
                        local result = Remotes.CommF_:InvokeServer("TalkTrevor", "3")
                        if tonumber(result) == 0 then
                            FunctionsHandler.Trevor:Set('IsCompleted', true)
                            alert('[ Trevor ]', "Da nap thanh cong trai cho Trevor! FlamingoAccess da mo!")
                        end
                    else
                        alert('[ Fruit Sniper ]', "Nhat duoc trai < 1M (" .. pickedTool.Name .. "), cat vao kho...")
                        StoreLooseFruits()
                        task.wait(1)
                    end
                end
            end
            return
        end

        -- Server khong co trai -> Hop server den server co trai (API Kurinian)
        SetTask("MainTask", "Fruit Sniper | Hopping to fruit server (Kurinian API)...")
        alert('[ Fruit Sniper ]', "Hop server tim trai (Kurinian API)...")
        FastServerHopFruit()
        task.wait(5)
        return
    end
end)

    FunctionsHandler.ThirdSeaPuzzle:RegisterMethod("Refresh", function()
        if ScriptStorage.PlayerData.Level < 1500 or SeaIndex ~= 2 then return nil end
        
        -- 1. BAT BUOC phai co non Warrior Helmet (hoan thanh Colosseum / Bartilo Quest)
        local hasHelmet = (ScriptStorage.Backpack and ScriptStorage.Backpack['Warrior Helmet']) or (ScriptStorage.Tools and ScriptStorage.Tools['Warrior Helmet']) or false
        if not hasHelmet and GetInventoryItems then
            for _, it in ipairs(GetInventoryItems()) do
                if it.Name == "Warrior Helmet" then hasHelmet = true break end
            end
        end
        if not hasHelmet then
            local ok, progress = pcall(function()
                return Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo")
            end)
            if not ok or tonumber(progress) ~= 3 then
                SetTask("MainTask", "Third Sea | Complete Bartilo quest first")
                return nil
            end
        end

        -- 2. BAT BUOC phai DA NAP TRAI >= 1M CHO TREVOR (FlamingoAccess):
        local hasFlamingoAccess = false
        pcall(function()
            local unlockables = Remotes.CommF_:InvokeServer("GetUnlockables")
            if typeof(unlockables) == "table" and HasTrevorAccess(unlockables) then
                hasFlamingoAccess = true
            end
        end)
        if not hasFlamingoAccess then
            pcall(function()
                local t3 = Remotes.CommF_:InvokeServer("TalkTrevor", "3")
                if tonumber(t3) == 0 then
                    hasFlamingoAccess = true
                end
            end)
        end
        if not hasFlamingoAccess then
            return nil
        end

        local ok, zprog = pcall(function()
            return Remotes.CommF_:InvokeServer("ZQuestProgress", "Check")
        end)
        if not ok then return nil end
        if zprog ~= nil then zprog = tonumber(zprog) or zprog end
        ZQuestProgress = zprog
        if zprog == nil then
            FunctionsHandler.ThirdSeaPuzzle:Set("State", "DonSwan")
            return "DonSwan"
        elseif zprog == 0 then
            FunctionsHandler.ThirdSeaPuzzle:Set("State", "Indra")
            return "Indra"
        elseif zprog == 1 then
            FunctionsHandler.ThirdSeaPuzzle:Set("State", "TravelZou")
            return "TravelZou"
        end
        return nil
    end)
    function KaitunBossRespawnTimer(bossName)
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local marker = origin and origin:FindFirstChild(string.upper(bossName) .. " Respawn Marker")
        local gui = marker and marker:FindFirstChild("RespawnTimer")
        local frame = gui and gui:FindFirstChild("Frame")
        local timer = frame and frame:FindFirstChild("Timer")
        if not timer or not timer:IsA("TextLabel") then return nil end
        local text = timer.Text:gsub("<[^>]+>", "")
        local minutes, seconds = text:match("(%d+):(%d%d)")
        if not minutes then return nil end
        return string.format("%02d:%02d", tonumber(minutes), tonumber(seconds)), tonumber(minutes) * 60 + tonumber(seconds)
    end
    doorPos = Vector3.new(2284.81299, 21.7887726, 912.070251)
    FunctionsHandler.ThirdSeaPuzzle:RegisterMethod('Start', function(state)
        state = state or FunctionsHandler.ThirdSeaPuzzle:Get("State")
        local character = game.Players.LocalPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        if state == "DonSwan" then
            local entranceCF = CFrame.new(-286.926025, 312.458679, 590.981018)
            local swanRoomCF = CFrame.new(2284.91, 20, 865.48)
            local inRoom = (hrp.Position - swanRoomCF.Position).Magnitude <= 250
            if not inRoom then
                if (hrp.Position - entranceCF.Position).Magnitude > 12 then
                    SetTask("MainTask", "Third Sea | Moving to Don Swan entrance")
                    TweenController.Create(entranceCF)
                    return
                end
                TweenController.StopMovement()
                local lastClick = FunctionsHandler.ThirdSeaPuzzle:Get("SwanDoorClickAt") or -math.huge
                if os.clock() - lastClick >= 2 then
                    FunctionsHandler.ThirdSeaPuzzle:Set("SwanDoorClickAt", os.clock())
                    SetTask("MainTask", "Third Sea | Jumping + clicking Don Swan entrance")
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.Health > 0 then
                        humanoid.PlatformStand = false
                        humanoid.Jump = true
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                    if mouse1click then
                        mouse1click()
                    else
                        local input = game:GetService("VirtualUser")
                        input:CaptureController()
                        input:Button1Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                        task.wait(0.05)
                        input:Button1Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                    end
                end
                task.wait(0.3)
                return
            end
            TweenController.HoldPosition(swanRoomCF)
            local tWait = os.time() + 4
            local isDonSwanAlive = false
            while os.time() < tWait do
                task.wait(0.2)
                local ds = workspace.Enemies:FindFirstChild("Don Swan")
                if ds and ds:FindFirstChildOfClass("Humanoid") and ds.Humanoid.Health > 0 and ds:FindFirstChild("HumanoidRootPart") then
                    isDonSwanAlive = true
                    break
                end
            end
            if isDonSwanAlive then
                SetTask("MainTask", "Auto Third Sea - Defeating Don Swan")
                CombatController.Attack("Don Swan")
                FunctionsHandler.ThirdSeaPuzzle:Set("State", nil)
            else
                local countdown = KaitunBossRespawnTimer("Don Swan")
                SetTask("MainTask", "Third Sea | Waiting for Don Swan" .. (countdown and " | Respawn: " .. countdown or ""))
                TweenController.HoldPosition(swanRoomCF)
            end
        elseif state == "Indra" then
            local progress = tonumber(Remotes.CommF_:InvokeServer("ZQuestProgress", "Check"))
            if progress == 1 then
                FunctionsHandler.ThirdSeaPuzzle:Set("State", "TravelZou")
                CombatController.StopCombat()
                SetTask("MainTask", "Third Sea | Quest completed - travelling")
                Remotes.CommF_:InvokeServer("TravelZou")
                return
            end
            SetTask("MainTask", "Third Sea Puzzle | Defeating rip_indra")
            pcall(function() Remotes.CommF_:InvokeServer("ZQuestProgress", "Begin") end)
            task.wait(0.5)
            local active = true
            task.spawn(function()
                while active do
                    task.wait(1)
                    if not active then break end
                    local ok, value = pcall(function() return Remotes.CommF_:InvokeServer("ZQuestProgress", "Check") end)
                    if active and ok and tonumber(value) == 1 then
                        FunctionsHandler.ThirdSeaPuzzle:Set("State", "TravelZou")
                        SetTask("MainTask", "Third Sea | Quest completed - travelling")
                        CombatController.StopCombat()
                        break
                    end
                end
            end)
            local ok, err = xpcall(function() CombatController.Attack("rip_indra") end, function(e) return tostring(e) end)
            active = false
            if not ok then error(err, 0) end
            progress = tonumber(Remotes.CommF_:InvokeServer("ZQuestProgress", "Check"))
            FunctionsHandler.ThirdSeaPuzzle:Set("State", progress == 1 and "TravelZou" or nil)
            if progress == 1 then
                SetTask("MainTask", "Third Sea | Quest completed - travelling")
                Remotes.CommF_:InvokeServer("TravelZou")
            end
        elseif state == "TravelZou" then
            SetTask("MainTask", "Third Sea Puzzle | Teleporting to Third Sea")
            CombatController.StopCombat()
            Remotes.CommF_:InvokeServer("TravelZou")
        end
    end)
    FunctionsHandler.Yama:RegisterMethod('Refresh', function()
        if not Config.Items.CDK or SeaIndex ~= 3 then return end
        if ScriptStorage.Backpack.Yama then return end
        local count=FunctionsHandler.Yama:Get("EliteCount")
        if count==nil or tick()>=(FunctionsHandler.Yama:Get("EliteProgressRefreshAt") or 0) then
            count=tonumber(Remotes.CommF_:InvokeServer("EliteHunter", "Progress")) or 0
            FunctionsHandler.Yama:Set("EliteCount",count)
            FunctionsHandler.Yama:Set("EliteProgressRefreshAt",tick()+3)
        end
        if count>=30 then return "Claim" end
        for _,name in ipairs({"Urban","Deandre","Diablo"}) do
            if ScriptStorage.Enemies[name] then return "FarmElite" end
        end
    end)
    FunctionsHandler.Yama:RegisterMethod("Start", function(state)
        if state=="FarmElite" then
            local count=FunctionsHandler.Yama:Get("EliteCount") or 0
            SetTask("MainTask","Yama | Elite "..tostring(count).."/30")
            for _,name in ipairs({"Urban","Deandre","Diablo"}) do
                if ScriptStorage.Enemies[name] then
                    CombatController.Attack(name)
                    return
                end
            end
            return
        end
        SetTask("MainTask","Yama | Claiming sword")
        local waterfall=workspace.Map:FindFirstChild("Waterfall")
        local sealed=waterfall and waterfall:FindFirstChild("SealedKatana")
        if not sealed then
            local fake=game:GetService("ReplicatedStorage").FakeIslands:FindFirstChild("Waterfall")
            if fake then TweenController.Create(fake:GetModelCFrame()) end
            return
        end
        local hitbox=sealed:FindFirstChild("Hitbox")
        local click=hitbox and hitbox:FindFirstChildOfClass("ClickDetector")
        if click then fireclickdetector(click) end
    end)
    FunctionsHandler.Tushita:RegisterMethod("Refresh", function()
        if not Config.Items.CDK or SeaIndex ~= 3 then return end
        if ScriptStorage.PlayerData.Level < 2000 or ScriptStorage.Backpack.Tushita then return end
        local torch=LocalPlayer.Backpack:FindFirstChild("Holy Torch")
            or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Holy Torch"))
        if torch or ScriptStorage.Enemies["rip_indra True Form"] or ScriptStorage.Enemies.Longma then return true end
    end)
    FunctionsHandler.Tushita:RegisterMethod("Start", function()
        SetTask("MainTask", "Tushita | Checking puzzle")
        local progress = Remotes.CommF_:InvokeServer("TushitaProgress")
        if type(progress)~="table" then progress={OpenedDoor=false} end
        if not progress.OpenedDoor then
            local torch = LocalPlayer.Backpack:FindFirstChild("Holy Torch")
                or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Holy Torch"))
            if torch then
                local fallback={
                    Vector3.new(-10752.79,413.98,-9367.36),
                    Vector3.new(-11671.51,334.05,-9474.32),
                    Vector3.new(-12131.79,520.37,-10655.04),
                    Vector3.new(-13335.09,485.47,-6985.52),
                    Vector3.new(-13488.12,335.76,-7923.95),
                }
                local torches=progress.Torches or {}
                for index=1,5 do
                    if torches[index]~=true then
                        SetTask("MainTask","Tushita | Lighting torch "..index.."/5")
                        FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Holy Torch")
                        local turtle=workspace.Map:FindFirstChild("Turtle")
                        local folder=turtle and turtle:FindFirstChild("QuestTorches")
                        local part=folder and folder:FindFirstChild("Torch"..index)
                        local target=part and part.CFrame or CFrame.new(fallback[index])
                        TweenController.Create(target)
                        if CaculateDistance(target)<10 then
                            Remotes.CommF_:InvokeServer("TushitaProgress","Torch",index)
                        end
                        return
                    end
                end
                SetTask("SubTask","Waiting for Tushita door to open")
                return
            end
            local indra = workspace.Enemies:FindFirstChild("rip_indra True Form")
            if not indra then return end
            SetTask("MainTask", "Tushita | Taking Holy Torch")
            TweenController.Create(CFrame.new(5714, 20, 256))
            return
        end
        local longma = workspace.Enemies:FindFirstChild("Longma")
        if longma then
            SetTask("MainTask", "Tushita | Defeating Longma")
            CombatController.Attack("Longma")
        end
    end)
    FunctionsHandler.PirateRaid:RegisterMethod("Refresh", function()
        local k = FunctionsHandler.PirateRaid:Get('Senque')
        return k and os.time() - k < 500
    end)
    FunctionsHandler.PirateRaid:RegisterMethod("Start", function()
        local k = GetMonAsSortedRange()
        local h = Vector3.new(-5543.5327148438, 313.80062866211, -2964.2585449219)
        if k[1] then
            local X, w = k[1]:FindFirstChildOfClass("Humanoid"), k[1]:FindFirstChild("HumanoidRootPart")
            if w and X and X.Health > 0 and CaculateDistance(w.CFrame, h) < 500 then
                CombatController.Attack(k[1].Name)
                return
            end
        end
        TweenController.Create(h)
    end)
    function isnight()
        local c = game.Lighting.ClockTime;
            if c >= 16 or c < 5 then
                return true
            end
    return false
    end
    function CheckFullMoon()
        return game:GetService("Lighting"):GetAttribute("MoonPhase") == 5
    end
local function FarmChestFast()
    if not game.Players.LocalPlayer.Character or not game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    local ChestFolder = workspace:WaitForChild("ChestModels")
    local sorted = {}
    local myPos = game.Players.LocalPlayer.Character.HumanoidRootPart.Position

    for _, chest in ipairs(ChestFolder:GetChildren()) do
        if chest:IsA("Model") then
            local root = chest.PrimaryPart or chest:FindFirstChild("RootPart", true)
            if root then
                table.insert(sorted, {
                    Model = chest,
                    Root  = root,
                    Dist  = (root.Position - myPos).Magnitude
                })
            end
        end
    end
    table.sort(sorted, function(a, b) return a.Dist < b.Dist end)
    if #sorted == 0 then
        SetTask("SubTask", "Waiting for chests in this server")
        return
    end
    local collected = 0
    for _, data in ipairs(sorted) do

        if ScriptStorage.Tools["Fist of Darkness"] then
            SetTask("SubTask", "Đã có Fist of Darkness!")
            return "FOD"
        end

        if collected >= 50 then
            SetTask('SubTask', "Đủ 50 chest => Hop")
            return
        end
        local chest = data.Model
        if not chest or not chest.Parent or not chest:IsDescendantOf(ChestFolder) then
            continue
        end

        for _, part in ipairs(game.Players.LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end

        local attempts = 0
        repeat
            attempts += 1

            if not game.Players.LocalPlayer.Character or not game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then break end
            if not chest or not chest.Parent or not chest:IsDescendantOf(ChestFolder) then break end
            if ScriptStorage.Tools["Fist of Darkness"] then return "FOD" end
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = data.Root.CFrame + Vector3.new(0, 2, 0)
            task.wait(0.15)
        until not chest.Parent
            or not chest:IsDescendantOf(ChestFolder)
            or attempts >= 20

        if not chest.Parent or not chest:IsDescendantOf(ChestFolder) then
            collected += 1
        end

        if collected > 0 and collected % 10 == 0 then
            SetTask("SubTask", "Reset Character")
            local hum = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.Health = 0
                repeat task.wait(0.2)
                until game.Players.LocalPlayer.Character
                    and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").Health > 0
            end
        end
    end
    SetTask("SubTask", "Waiting for chests to respawn in this server")
end
local soulSwampStartedAt=nil
FunctionsHandler.SoulGuitar:RegisterMethod("Refresh", function()
    if not Config.Items.SkullGuitar then return end
    if ScriptStorage.Backpack['Skull Guitar'] then return end
    if ScriptStorage.PlayerData.Fragments < 5000 then return end
    if ScriptStorage.PlayerData.Level < MaxLevel then return end

    if not ScriptStorage.Backpack['Dark Fragment'] then
        if SeaIndex ~= 2 then
            return "TravelSea2"  
        else
            if ScriptStorage.Enemies.Darkbeard then
                return "HopDarkbeard" 
            else 
                return "FarmFragment" 
            end
        end
    end-------

        local k = tonumber((ScriptStorage.Backpack['Ectoplasm'] or {Count = 0})["Count"]) or 0
        local h = tonumber((ScriptStorage.Backpack["Bones"] or {Count = 0})['Count']) or 0
        if k < 250 then return 1 end
        if SeaIndex ~= 3 then Remotes.CommF_:InvokeServer("TravelZou");return end
        if h < 500 then return "FarmBones" end
        SoulGuitarProcess = Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", 'Check')
        if not SoulGuitarProcess then
            Remotes.CommF_:InvokeServer("gravestoneEvent", 2)
            if not CheckFullMoon() then
                return
            end
            return 7
        end
        if not SoulGuitarProcess.Swamp then return 2
        elseif not SoulGuitarProcess.Gravestones then return 3
        elseif not SoulGuitarProcess.Ghost then return 4
        elseif not SoulGuitarProcess.Trophies then return 5
        elseif not SoulGuitarProcess.Pipes then return 6
        elseif h >= 500 and not ScriptStorage.Backpack["Skull Guitar"] then return 8 end
    end)

FunctionsHandler.SoulGuitar:RegisterMethod('Start', function(k)
    if k == "TravelSea2" then
        SetTask("MainTask", "Soul Guitar | No Dark Fragment | Travelling to Sea 2")
        Remotes.CommF_:InvokeServer("TravelDressrosa")
        task.wait(10)
        return
    end
    if k == "FarmFragment" then
    SetTask("MainTask", "Soul Guitar | Farming Chest for Fist of Darkness")
    local result = FarmChestFast()
    if result == "FOD" then
        if ScriptStorage.Enemies["Darkbeard"] then
            SetTask("MainTask", "Soul Guitar | Attacking Darkbeard")
            CombatController.Attack("Darkbeard")
            return
        end
        if ScriptStorage.Tools["Fist of Darkness"] then 
            TweenController.Create(CFrame.new(3780.00391, 18.5, -3499.56689))
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Fist of Darkness")
            return
        end
    end
    end
    if k == "HopDarkbeard" then
        if ScriptStorage.Enemies["Darkbeard"] then
            SetTask("MainTask","Soul Guitar | Attacking Darkbeard")
            CombatController.Attack("Darkbeard")
            return
        end
        return
    end
    if k == "FarmBones" then
        SetTask("MainTask","Soul Guitar | Farming Bones "..tostring((ScriptStorage.Backpack.Bones or {Count=0}).Count or 0).."/500")
        CombatController.Attack({"Reborn Skeleton","Living Zombie","Demonic Soul","Posessed Mummy"})
        return
    end
        if k == 7 then
            while CaculateDistance(CFrame.new(-8654.0, 140, 6167)) > 5 do
                task.wait()
                TweenController.Create(CFrame.new(-8654.0, 140, 6167))
            end
            SoulGuitarProcess = Remotes.CommF_:InvokeServer("gravestoneEvent", 2, true)
        elseif k == 1 then
            if SeaIndex ~= 2 then
                SetTask("MainTask", 'Teleport to second sea to farm ectoplasm')
                return Remotes.CommF_:InvokeServer("TravelDressrosa")
            else
                SetTask("MainTask", "Farming ectoplasms for soul guitar")
                CombatController.Attack({"Ship Deckhand", "Ship Engineer", 'Ship Steward', "Ship Officer"})
                return
            end
        elseif k == 2 then
            local center=Vector3.new(-10171.76,138.63,6008.07)
            local zombies={}
            local target,targetHealth=nil,-1
            for _,mob in ipairs(workspace.Enemies:GetChildren()) do
                local humanoid=mob:FindFirstChildOfClass("Humanoid")
                local root=mob:FindFirstChild("HumanoidRootPart")
                if mob.Name=="Living Zombie" and humanoid and root and humanoid.Health>0
                    and (root.Position-center).Magnitude<500 then
                    zombies[#zombies+1]=mob
                    if humanoid.Health>targetHealth then target,targetHealth=mob,humanoid.Health end
                end
            end
            if #zombies<6 then
                soulSwampStartedAt=nil
                SetTask("MainTask","Soul Guitar | Waiting for Living Zombies "..#zombies.."/6")
                TweenController.Create(CFrame.new(center+Vector3.new(0,20,0)))
                return
            end
            soulSwampStartedAt=soulSwampStartedAt or tick()
            if tick()-soulSwampStartedAt>90 then
                soulSwampStartedAt=nil
                SetTask("SubTask","Waiting for six Living Zombies in this server")
                return
            end
            SetTask("MainTask","Soul Guitar | Swamp Zombies "..#zombies.." remaining")
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee")
            CombatController.Grab("Living Zombie")
            local targetRoot=target and target:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                TweenController.Create(targetRoot.CFrame*CFrame.new(7,20,0))
                if CaculateDistance(targetRoot.CFrame)<65 then W:Attack() end
            end
        elseif k == 3 then
            local W = workspace.Map["Haunted Castle"]
            while CaculateDistance(CFrame.new(-8800.0, 178, 6033)) > 10 do
                task.wait()
                SetTask("MainTask", "Soul Guitar task 2 / 5: completing placards")
                TweenController.Create(CFrame.new(-8800.0, 178, 6033))
            end
            for h, X in {Placard1 = "Right", Placard2 = "Right", Placard3 = "Left", Placard4 = 'Right', Placard5 = 'Left', Placard6 = 'Left', Placard7 = "Left"} do
                fireclickdetector(W[h][X].ClickDetector)
            end
        elseif k == 4 then
            Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Ghost")
        elseif k == 5 then
            if CaculateDistance(CFrame.new(-9530.0126953125, 6.104853630065918, 6054.83349609375)) > 30 then
                TweenController.Create(CFrame.new(-9530.0126953125, 6.104853630065918, 6054.83349609375))
            else
                local W = workspace.Map['Haunted Castle'].Tablet
                for h, h in pairs(BlankTablets) do
                    local X = W[h]
                    if X.Line.Rotation.Z ~= 0 then
                        repeat task.wait() fireclickdetector(X.ClickDetector) until X.Line.Rotation.Z == 0
                    end
                end
                for h, X in pairs(Trophy) do
                    local w = workspace.Map["Haunted Castle"].Trophies.Quest[X].Handle.CFrame
                    w = tostring(w)
                    w = w:split(", ")[4]
                    local X = "180"
                    if w == "1" or w == "-1" then X = "90" end
                    if not string.find(tostring(W[h].Line.Rotation.Z), X) then
                        repeat task.wait() fireclickdetector(W[h].ClickDetector) until string.find(tostring(W[h].Line.Rotation.Z), X)
                    end
                end
            end
        elseif k == 6 then
            for W, h in pairs(Pipes) do
                pcall(function()
                    local X = workspace.Map['Haunted Castle']['Lab Puzzle'].ColorFloor.Model[W]
                    if X.BrickColor.Name ~= h then
                        repeat task.wait() fireclickdetector(X.ClickDetector) until X.BrickColor.Name == h
                    end
                end)
            end
            Remotes.CommF_:InvokeServer('soulGuitarBuy')
        elseif k == 8 then
            Remotes.CommF_:InvokeServer('soulGuitarBuy')
        end
    end)

    FunctionsHandler.CursedDualKatana:RegisterMethod("Refresh", function()
        if not Config.Items.CDK then return end
        local bag = ScriptStorage.Backpack
        if ScriptStorage.PlayerData.Level < MaxLevel then return end
        if bag["Cursed Dual Katana"] or not bag.Tushita or (tonumber(bag.Tushita.Mastery) or 0)<350
            or not bag.Yama or (tonumber(bag.Yama.Mastery) or 0)<350 then return end
        if SeaIndex ~= 3 then Remotes.CommF_:InvokeServer("TravelZou");return end
        SetTask("MainTask", "Cursed Dual Katana | Checking Progress")
        local turtle=workspace.Map:FindFirstChild("Turtle")
        local cursed=turtle and turtle:FindFirstChild("Cursed")
        if not cursed then
            TweenController.Create(CFrame.new(-12133,577,-6707))
            return
        end
        if not CdkProgess or tick()-(CdkProgressCheckedAt or 0)>2 then
            CdkProgess=Remotes.CommF_:InvokeServer("CDKQuest","Progress")
            CdkProgressCheckedAt=tick()
        end
        local progress=CdkProgess
        if type(progress)~="table" then return end
        if cursed:FindFirstChild("Breakable") or Remotes.CommF_:InvokeServer("CDKQuest","OpenDoor")~="opened" then
            return {"break"}
        end
        local swords={Good="Tushita",Evil="Yama"}
        ScriptStorage.CdkCache=nil
        for _,side in ipairs({"Good","Evil"}) do
            local value=progress[side]
            if type(value)=="number" and value<=-3 then
                local stage=-value-2
                if side=="Evil" and stage==3 and not ScriptStorage.Enemies["Soul Reaper"] then return end
                if side=="Good" and stage==3 and not ScriptStorage.Enemies["Cake Queen"] then return end
                ScriptStorage.CdkCache={side,stage}
                return ScriptStorage.CdkCache
            end
        end
        for _,side in ipairs({"Good","Evil"}) do
            local value=progress[side]
            if type(value)=="number" and value>=-1 and value<3 then
                if not ScriptStorage.Tools[swords[side]] then
                    Remotes.CommF_:InvokeServer("LoadItem",swords[side])
                end
                SetTask("SubTask","Starting "..swords[side].." scroll")
                Remotes.CommF_:InvokeServer("CDKQuest","StartTrial",side)
                CdkProgess=nil
                return
            end
        end
        if progress.Good==4 and progress.Evil==4 then
            return {'burn 2'}
        end
        if type(progress.Good)=="number" and type(progress.Evil)=="number"
            and progress.Good>=3 and progress.Evil>=3 then
            return {"burn"}
        end
        SetTask("SubTask","Waiting for CDK scroll progress")
    end)
    FunctionsHandler.CursedDualKatana:RegisterMethod("GetHazeMon", function()
        local haze=LocalPlayer:FindFirstChild("QuestHaze")
        if not haze then return nil end
        local remaining={}
        for _,mob in ipairs(haze:GetChildren()) do
            if mob:IsA("ValueBase") and tonumber(mob.Value) and mob.Value>0 then
                remaining[#remaining+1]=mob
            end
        end
        table.sort(remaining,function(a,b)
            local aPos=a:GetAttribute("Position")
            local bPos=b:GetAttribute("Position")
            return (aPos and CaculateDistance(aPos) or math.huge)
                < (bPos and CaculateDistance(bPos) or math.huge)
        end)
        return remaining[1] and remaining[1].Name or nil
    end)
    FunctionsHandler.CursedDualKatana:RegisterMethod("DoDimension", function(k)
        local W = string.gsub(k, ' ', "")
        local k = os.time()
        repeat
            task.wait()
            TweenController.Create(LocalPlayer.Character.HumanoidRootPart.CFrame)
            if os.time() - k > 60 then return end
        until os.time() - TorchEnabledTime < 10
        repeat
            task.wait()
            local k = workspace.Map:WaitForChild(W, 10)
            if k then
                for h, h in k:GetChildren() do
                    if h and string.find(h.Name, "Torch") and h:FindFirstChild('ProximityPrompt') and h.ProximityPrompt.Enabled then
                        LocalPlayer.Character.HumanoidRootPart.CFrame = h.CFrame
                        h.ProximityPrompt.HoldDuration = 0
                        task.wait(1)
                        local X = game:GetService("VirtualInputManager")
                        X:SendKeyEvent(true, "E", 0, game)
                        X:SendKeyEvent(false, "E", 0, game)
                        fireproximityprompt(workspace.Map:WaitForChild(W, 10):FindFirstChild(tostring(h)).ProximityPrompt)
                    end
                    for W, W in workspace.Enemies:GetChildren() do
                        local h = W:FindFirstChild("HumanoidRootPart")
                        local X = W:FindFirstChildOfClass("Humanoid")
                        if h and X and CaculateDistance(h.CFrame) < 1000 then CombatController.Attack(W.Name) end
                    end
                end
                ExitDoor = k:FindFirstChild("Exit")
                print("exit door", ExitDoor)
                if ExitDoor then
                    PortalBrick = tostring(ExitDoor.BrickColor)
                    print("Brick color", ExitDoor, ExitDoor.BrickColor, PortalBrick)
                end
            else
                print('no island idk wt-')
            end
            print('loop damn', PortalBrick)
        until PortalBrick == 'Olive' or PortalBrick == "Cloudy grey"
        print('leave')
        while os.time() - DoneCdkTick > 15 do
            TweenController.Create(ExitDoor.CFrame + Vector3.new(0, math.random(1, 5), 0))
            task.wait()
        end
        SetTask("SubTask", "CDK dimension complete")
    end)
function GetBlueGear()
    for _, v in workspace.Map.MysticIsland:GetDescendants() do
        if v:IsA('MeshPart') then
            if v.MeshId == 'rbxassetid://10153114969' then
                if v.Transparency ~= 1 then
                    return v.CFrame
                end
            end
        end
    end
end
local RaceV4CheckCache, RaceV4CheckTime = nil, 0
FunctionsHandler.PullLever:RegisterMethod("Refresh", function()
    if not Config.Items.PullLever then return end
    if ScriptStorage.PlayerData.Level < MaxLevel then return end
    if Remotes.CommF_:InvokeServer('CheckTempleDoor') then return end
    if not ScriptStorage.Backpack["Valkyrie Helm"] or not ScriptStorage.Backpack["Mirror Fractal"] then return end
    if (tonumber(Remotes.CommF_:InvokeServer("getRaceLevel")) or 0)<3 then return end

    if SeaIndex ~= 3 then return "TravelToSea3" end
    if RaceV4CheckCache == nil or tick() - RaceV4CheckTime > 3 then
        RaceV4CheckCache = Remotes.CommF_:InvokeServer('RaceV4Progress', 'Check')
        RaceV4CheckTime = tick()
    end
    AiChoMaDiGatCan = RaceV4CheckCache
    SetTask("MainTask", "Pull Lever")
    if not AiChoMaDiGatCan or AiChoMaDiGatCan==0 or AiChoMaDiGatCan==1 then
        return 1
    elseif AiChoMaDiGatCan==2 or AiChoMaDiGatCan==3 then
        return AiChoMaDiGatCan
    elseif AiChoMaDiGatCan==4 or AiChoMaDiGatCan==true then
        local mirage=workspace.Map:FindFirstChild("MysticIsland")
        local clock=game.Lighting.ClockTime
        if mirage and (clock>=18 or clock<5) then return 4 end
        SetTask("SubTask",mirage and "Waiting for night on Mirage" or "Waiting for Mirage in this server")
    end

end)
FunctionsHandler.PullLever:RegisterMethod("Start", function(State)
    if State == "TravelToSea3" then
        SetTask("MainTask", "Pull Lever | Travelling to Third Sea")
        Remotes.CommF_:InvokeServer("TravelZou")
        task.wait(10)
        return
            end
    if State == 3 then
        SetTask("SubTask","Continuing Temple of Time quest")
        Remotes.CommF_:InvokeServer("RaceV4Progress","Continue")
        RaceV4CheckTime=0
        return
    end
    if State == 1 or State == 2 then
        SetTask("SubTask", "Get Quest Pull Lever")
        if PullLeverQuestDebounce and tick() - PullLeverQuestDebounce < 8 then return end
            TweenController.Create(CFrame.new(3032, 2280, -7325))
                        if CaculateDistance(CFrame.new(3032, 2280, -7325)) < 30 then
                            PullLeverQuestDebounce = tick()
                            if not game.Workspace.Map:FindFirstChild("Temple of Time") then
                            game.ReplicatedStorage.MapStash["Temple of Time"].Parent = workspace.Map
                            end
                            Remotes.CommF_:InvokeServer('RaceV4Progress', 'Begin')
                            game:GetService('ReplicatedStorage').Remotes.CommF_:InvokeServer('RaceV4Progress', 'Check')
                            game:GetService('ReplicatedStorage').Remotes.CommF_:InvokeServer('RaceV4Progress',
                                'Teleport')
                            task.wait(2)
                            TweenController.Create(CFrame.new(28613, 14896, 106))
                            game:GetService('ReplicatedStorage').Remotes.CommF_:InvokeServer('RaceV4Progress', 'Check')
                            game:GetService('ReplicatedStorage').Remotes.CommF_:InvokeServer('RaceV4Progress',
                                'TeleportBack')
                            RaceV4CheckTime = 0
                            AiChoMaDiGatCan = Remotes.CommF_:InvokeServer('RaceV4Progress', 'Check')
                            return
                        end
            return
    end
    if State == 4 then
        SetTask("SubTask", "Go to Mirage Island")
        local BlueGear = GetBlueGear()
                GatCanChuaNguoiDep = Remotes.CommF_:InvokeServer('CheckTempleDoor')
                    if BlueGear then
                        TweenController.Create(BlueGear)
                        SetTask("SubTask", "Pull Lever | Done")
                        return true
                    else
                        TweenController.Create(workspace.Map.MysticIsland.Center.CFrame * CFrame.new(0, 400, 0))
                            if CaculateDistance(workspace.Map.MysticIsland.Center.CFrame * CFrame.new(0, 400, 0)) < 20 then
                                LocalPlayer.CameraMaxZoomDistance = 0.5
                                LocalPlayer.CameraMaxZoomDistance = 200
                                workspace.CurrentCamera.CFrame = CFrame.new(
                                    workspace.CurrentCamera.CFrame.Position,
                                        game.Lighting:GetMoonDirection() + workspace.CurrentCamera.CFrame.Position)

                                        game.ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility")
                            end
                        return
                    end
    end


end)
FunctionsHandler.MirrorAndValk:RegisterMethod("Refresh", function()
    if not Config.Items.MM then return end
    if not ScriptStorage.Melees.Godhuman then return end
    if ScriptStorage.PlayerData.Level < MaxLevel then return end
    local hasMirror = ScriptStorage.Backpack["Mirror Fractal"] ~= nil
    local hasValk = ScriptStorage.Backpack["Valkyrie Helm"] ~= nil
    if hasMirror and hasValk then return end
    if SeaIndex ~= 3 then return {TravelToSea3 = true} end
    if not hasValk and ScriptStorage.Enemies["rip_indra True Form"] then
        return {AttackBoss="rip_indra True Form"}
    end
    if not hasMirror and ScriptStorage.Enemies["Dough King"] then
        return {AttackBoss="Dough King"}
    end
    if ScriptStorage.Tools["God's Chalice"] or ScriptStorage.Tools["Sweet Chalice"] then return end
    return
end)
    
FunctionsHandler.MirrorAndValk:RegisterMethod("Start", function(State)
    if State.TravelToSea3 then
        SetTask("MainTask", "Mirror And Valk | Travelling to Third Sea")
        Remotes.CommF_:InvokeServer("TravelZou")
        task.wait(10)
        return
    end

    if State.AttackBoss then
        SetTask("MainTask", "Priority Boss | Attacking " .. State.AttackBoss)
        CombatController.Attack(State.AttackBoss)
        return
    end
end)


    FunctionsHandler.CursedDualKatana:RegisterMethod("Start", function(k)
        SetTask("MainTask", "Cursed Dual Katana | Starting " .. tostring(k[1]) .. (k[2] and (' ' .. tostring(k[2])) or ""))
        local W = workspace.Map.Turtle.Cursed
        if k[1] == 'break' then
            local breakable=W:FindFirstChild("Breakable")
            TweenController.Create(breakable and breakable.CFrame or CFrame.new(-12133,577,-6707))
            if CaculateDistance(breakable and breakable.CFrame or CFrame.new(-12133,577,-6707))>10 then return end
            Remotes.CommF_:InvokeServer('CDKQuest', "OpenDoor")
            Remotes.CommF_:InvokeServer("CDKQuest", "OpenDoor", true)
            CdkProgess = nil
            return
        end
        if k[1] == "burn 2" then
            if workspace.Map.Turtle.Cursed.Pedestal3.ProximityPrompt.Enabled then
                fireproximityprompt(workspace.Map.Turtle.Cursed.Pedestal3.ProximityPrompt)
                task.wait(4)
                pcall(function() LocalPlayer.Character.Humanoid.Health = 0 end)
                task.wait(10)
            else
                CDKAttempts = (CDKAttempts or 0) + 1
                TweenController.Create(CFrame.new(-12341.66796875, 603.3455810546875, -6550.6064453125))
                task.wait(5)
                pcall(function() LocalPlayer.Character.Humanoid.Health = 0 end)
                task.wait(5)
                CdkProgess = nil
            end
        elseif k[1] == "burn" then
            for W = 1, 3, 1 do
                local h = workspace.Map.Turtle.Cursed:FindFirstChild("Pedestal" .. W)
                if workspace.Map.Turtle.Cursed:FindFirstChild('Pedestal' .. W).ProximityPrompt.Enabled then
                    repeat
                        task.wait()
                        TweenController.Create(workspace.Map.Turtle.Cursed:FindFirstChild('Pedestal' .. W).CFrame)
                    until CaculateDistance(workspace.Map.Turtle.Cursed:FindFirstChild("Pedestal" .. W).CFrame) < 5
                    fireproximityprompt(workspace.Map.Turtle.Cursed:FindFirstChild("Pedestal" .. W).ProximityPrompt)
                    task.wait(3)
                    pcall(function() LocalPlayer.Character.Humanoid.Health = 0 end)
                end
                CdkProgess = nil
            end
        elseif k[1] == 'Evil' then
            if k[2] == 1 then
                local pirate=ScriptStorage.Enemies["Forest Pirate"]
                local root=pirate and pirate:FindFirstChild("HumanoidRootPart")
                TweenController.Create(root and root.CFrame or CFrame.new(-13345,332,-7630))
                if root then
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Sword")
                end
                CdkProgess = nil
            elseif k[2] == 2 then
                local haze=FunctionsHandler.CursedDualKatana.Methods.GetHazeMon:Call()
                if haze and haze~="nil" then CombatController.Attack(haze) end
                CdkProgess = nil
            elseif k[2] == 3 then
                if not ScriptStorage.Enemies["Soul Reaper"] then
                    return
                end
                Report("found cdk yama 3")
                while not (os.time() - TorchEnabledTime < 100 or not ScriptStorage.Enemies["Soul Reaper"]) do
                    SetTask("SubTask", "tweening to soul reaper")
                    task.wait()
                    if FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call() then
                        pcall(function() LocalPlayer.Character.Humanoid.Health = 0 end)
                    end
                    TweenController.Create(ScriptStorage.Enemies["Soul Reaper"]:GetModelCFrame())
                end
                if not ScriptStorage.Enemies["Soul Reaper"] then return end
                FunctionsHandler.CursedDualKatana.Methods.DoDimension.Callback("Hell Dimension")
                CdkProgess = nil
            end
        else
            if k[2] == 1 then
                for _,dealer in game.ReplicatedStorage.NPCs:GetChildren() do
                    if dealer.Name:find("Boat Dealer",1,true) then
                        repeat
                            task.wait()
                            if os.time() - DoneCdkTick < 15 then return end
                            TweenController.Create(dealer:GetModelCFrame())
                            RealNPC = nil
                            for _,npc in workspace.NPCs:GetChildren() do
                                if CaculateDistance(npc:GetModelCFrame(), dealer:GetModelCFrame()) < 20 then
                                    RealNPC = npc
                                    break
                                end
                            end
                        until CaculateDistance(dealer:GetModelCFrame()) < 5 and RealNPC
                        Remotes.CommF_:InvokeServer("CDKQuest", "BoatQuest", RealNPC)
                    end
                end
                CdkProgess = nil
            elseif k[2] == 2 then
                local castle=Vector3.new(-5543.533,313.801,-2964.259)
                SetTask("SubTask","Tushita scroll | Pirate Raid Castle")
                if CaculateDistance(castle)>100 then
                    TweenController.Create(castle)
                    return
                end
                local mob=GetMonAsSortedRange()[1]
                if mob and mob:FindFirstChild("HumanoidRootPart")
                    and (mob.HumanoidRootPart.Position-castle).Magnitude<800 then
                    CDKCastleWaitAt=nil
                    CombatController.Attack(mob.Name)
                    return
                end
                CDKCastleWaitAt=CDKCastleWaitAt or tick()
                if tick()-CDKCastleWaitAt>30 then
                    SetTask("SubTask","Waiting for Pirate Raid in this server")
                    CDKCastleWaitAt=tick()
                end
            elseif k[2] == 3 then
                local queenPosition=CFrame.new(-698.128,381.629,-11108.3486)
                if CaculateDistance(queenPosition)>150 then
                    SetTask("SubTask","Checking Cake Queen spawn")
                    TweenController.Create(queenPosition)
                    CDKQueenCheckAt=nil
                    return
                end
                CDKQueenCheckAt=CDKQueenCheckAt or tick()
                if not ScriptStorage.Enemies['Cake Queen'] then 
                    if tick()-CDKQueenCheckAt<3 then return end
                    return
                end
                CDKQueenCheckAt=nil
                repeat
                    task.wait()
                    SetTask("SubTask", "attacking cake queen")
                    CombatController.Attack("Cake Queen")
                until os.time() - TorchEnabledTime < 10 or not ScriptStorage.Enemies['Cake Queen']
                Report('Cake Queen')
                SetTask("SubTask", "Attack in Heavenly Dimension")
                FunctionsHandler.CursedDualKatana.Methods.DoDimension.Callback("Heavenly Dimension")
                CdkProgess = nil
            end
        end
    end)
    local k = {Listeners = {}}
    TorchEnabledTime = 0
    DoneCdkTick = 0
    getgenv().NotificationCallBack = (function(W)
        for h, X in k.Listeners do
            if string.find(string.lower(W), string.lower(h)) then X(W) end
        end
    end)
    function k:RegisterNotifyListener(W, h) k.Listeners[W] = h end
    k:RegisterNotifyListener('go!', function() LastRaidAlert = os.time() end)
    k:RegisterNotifyListener('raid', function() LastRaidAlert2 = os.time() end)
    k:RegisterNotifyListener("been spotted approaching", function() FunctionsHandler.PirateRaid:Set('Senque', os.time()) end)
    k:RegisterNotifyListener('job', function() FunctionsHandler.PirateRaid:Set('Senque', 0) end)
    k:RegisterNotifyListener("level", function() AddPoint() end)
    k:RegisterNotifyListener("torch", function() TorchEnabledTime = os.time() end)
    k:RegisterNotifyListener("scroll reacts", function() DoneCdkTick = os.time() end)
    k:RegisterNotifyListener("elite", function()
        FunctionsHandler.Yama:Set('EliteCount', Remotes.CommF_:InvokeServer("EliteHunter", "Progress"))
        alert("[KurinianHub ] ", "Elite defeated: " .. tostring(FunctionsHandler.Yama:Get("EliteCount") or 'n/a'))
    end)
    k:RegisterNotifyListener('the raid with', function()
        if ScriptStorage.PlayerData.Level < MaxLevel then return end
        Remotes.CommF_:InvokeServer('Awakener', "Awaken")
    end)
    k:RegisterNotifyListener('quest completed', function()
        J:RefreshQuest()
        task.wait()
        if not J:GetCurrentClaimQuest() then J:MarkAsCompleted() end
    end)
    -- Hook noti do: thay "Confront the prisoner before attacking!" + dang farm
    -- prisoner -> doi sang mob khac 30s (kill con nay khong tinh).
    k:RegisterNotifyListener('Confront the prisoner', function()
        getgenv().KaitunNoPrisonerUntil = tick() + 30
        warn("[Prisoner] confront canh bao -> doi mob khac 30s")
        pcall(function() SetTask("SubTask", "Prisoner confront - doi mob khac...") end)
    end)
    local k
    k = hookfunction(require(game.ReplicatedStorage.Notification).new, function(W, h)
        v21 = tostring(tostring(W or '') .. tostring(h or "")) or ""
        getgenv().NotificationCallBack(v21)
        return k(W, h)
    end)
    if SeaIndex ~= 1 then end
    function IfTableHaveIndex(k) for W in k do return true end end
    function GetServers()
        if LastServersDataPulled then
            if os.time() - LastServersDataPulled < 60 then return CachedServers end
        end
        for k = 1, 100, 1 do
            local W = game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(k)
            if IfTableHaveIndex(W) then
                LastServersDataPulled = os.time()
                CachedServers = W
                return W
            end
        end
    end
    -- Không spam InvokeServer __ServerBrowser 100 lần liên tục gây server rate-limit / kick
    -- spawn(function()
    --     GetServers()
    --     while task.wait(180) do GetServers() end
    -- end)    
    Storage = {WRITE_DELAY = .5, Data = {}}
    LocalPlayer = game.Players.LocalPlayer
    local k = ".storage_u_" .. tostring(LocalPlayer)
    function Decode(W) return Services.HttpService:JSONDecode(W) end
    function Encode(W) return Services.HttpService:JSONEncode(W) end
    function Storage.Set(W, h, X) W.Data[h] = X end
    function Storage.Get(W, h) return W.Data[h] end
    function Storage.Save(W) writefile(k, Encode(W.Data)) end
    if not isfile(k) then
        writefile(k, "{}")
        task.wait(1)
    end
    Storage.Data = {}
    pcall(function() Storage.Data = Decode(readfile(k) or '{}') end)
    local fruitStatus=getgenv().YamiStatus
    if fruitStatus then
        fruitStatus.FruitCount=math.max(fruitStatus.FruitCount,tonumber(Storage.Data.YamiFruitCount) or 0)
        Storage.Data.YamiFruitCount=fruitStatus.FruitCount
        if fruitStatus.SaveFruitCount then fruitStatus.SaveFruitCount() end
    end
    spawn(function() while task.wait(Storage.WRITE_DELAY) do Storage:Save() end end)
    CreateTraceback('Initalize', "Initalizing script..")
    -- Tránh re-require GuideModule trong vòng lặp — đã cache ở RefreshQuest
    local _lastMeleeControllerCall = 0
    local _registeredTaskCache = {}
    local ParsingTimes = 101  -- Bắt đầu farm ngay lập tức không bị delay
    local TasksOrderSea1 = {
        "ExpRedeem",
        "SecondSeaPuzzle",
        "LevelFarm",
        "Saber",
        "BossesTask",
        "MeleesController",
    }
        local TasksOrderSea2 = {
        "ExpRedeem",
        "ColosseumPuzzle",
        "Trevor",
        "ThirdSeaPuzzle",
        "UtillyItemsActivitation",
        "SpecialBossesTask",
        "BossesTask",
        "RaidController",
        "EvoRace",
        "MeleesController",
        "LevelFarm",
    }
    local TasksOrderSea3 = {
        "ExpRedeem",
        "UtillyItemsActivitation",
        "Tushita",
        "Yama",
        "CursedDualKatana",
        "SoulGuitar",
        "MirrorAndValk",
        "PullLever",
        "BossesTask",
        "SpecialBossesTask",
        "PirateRaid",
        "KataFragTask",
        "RaidController",
        "EvoRace",
        "MeleesController",
        "LevelFarm",
    }

    function RefreshTasksData()
        if _G.Stop or getgenv().YamiPaused then return end
        if _G.TasksDataRunning then
            if tick() - (_G.TasksDataRunningAt or 0) > 30 then
                _G.TasksDataRunning = false
            else
                return
            end
        end
        _G.TasksDataRunning = true
        _G.TasksDataRunningAt = tick()

        local function RunTaskExecution()
            -- [ƯU TIÊN TUYỆT ĐỐI CHO RAID (ĐI RAID KHÔNG BÁO FARM)]:
            if IsInRaid and IsInRaid() then
                if ParseCurrentQuest and ParseCurrentQuest() then
                    pcall(function()
                        if J and J.AbandonQuest then J.AbandonQuest() end
                        Remotes.CommF_:InvokeServer("AbandonQuest")
                    end)
                end
                if FunctionsHandler.RaidController and FunctionsHandler.RaidController.Initalized then
                    CurrentTaskName = "RaidController"
                    FunctionsHandler.RaidController.Methods.Start:Call()
                    return
                end
            end

            -- [ƯU TIÊN TUYỆT ĐỐI CHO MELEE QUEST / MUA VÕ]:
            -- Kiểm tra xem có Quest võ (Electric Claw, Dragon Talon...) hoặc mua võ mới (Black Leg...) đang sẵn sàng không
            local curQMob, curQTitle, curQProg, curQMax = nil, nil, nil, nil
            if ParseCurrentQuest then
                curQMob, curQTitle, curQProg, curQMax = ParseCurrentQuest()
            end

            local utillyTask = nil
            if FunctionsHandler.UtillyItemsActivitation and FunctionsHandler.UtillyItemsActivitation.Initalized then
                local okU, resU = pcall(FunctionsHandler.UtillyItemsActivitation.Methods.Refresh.Call, FunctionsHandler.UtillyItemsActivitation.Methods.Refresh, false)
                if okU and resU and (resU == "Previous Hero" or resU == "Uzoth" or resU == "Water Key" or resU == "Library Key") then
                    utillyTask = resU
                end
            end

            local meleeBuyTask = nil
            if not utillyTask and FunctionsHandler.MeleesController and FunctionsHandler.MeleesController.Initalized then
                local okM, resM = pcall(FunctionsHandler.MeleesController.Methods.Refresh.Call, FunctionsHandler.MeleesController.Methods.Refresh, false)
                if okM and resM then
                    meleeBuyTask = true
                end
            end

            if utillyTask or meleeBuyTask then
                _G.ActiveMeleeQuest = utillyTask or "Melee Task"
                if curQMob and J and J.AbandonQuest then
                    pcall(J.AbandonQuest)
                end
                pcall(function() Remotes.CommF_:InvokeServer("AbandonQuest") end)
                if CombatController and CombatController.StopCombat then
                    CombatController.StopCombat()
                end
                if TweenController and TweenController.StopMovement then
                    TweenController.StopMovement()
                end
                if utillyTask then
                    CurrentTaskName = "UtillyItemsActivitation"
                    FunctionsHandler.UtillyItemsActivitation.Methods.Start:Call(utillyTask)
                else
                    CurrentTaskName = "MeleesController"
                    FunctionsHandler.MeleesController.Methods.Start:Call()
                end
                _G.ActiveMeleeQuest = nil
                return
            end

            -- [CHỐNG VIỆC NỌ XỌ VIỆC KIA & KHÓA TIẾN TRÌNH QUEST]:
            local hasActiveQuestProgress = (curQMob and curQMob ~= "") or (curQProg and curQProg > 0)

            -- Ở Sea 1 khi đạt Level >= 700 và chưa xong puzzle sang Sea 2: Hủy quest cũ để ưu tiên làm SecondSeaPuzzle
            if SeaIndex == 1 and ScriptStorage.PlayerData.Level >= 700 and not FunctionsHandler.SecondSeaPuzzle:Get('IsCompleted') then
                if hasActiveQuestProgress then
                    pcall(function()
                        Remotes.CommF_:InvokeServer("AbandonQuest")
                    end)
                    hasActiveQuestProgress = false
                end
            end

            if hasActiveQuestProgress then
                -- 1. Kiểm tra Boss tối thượng khẩn cấp ở Sea 3
                if SeaIndex == 3 and CombatController and CombatController.FindTopPriorityBoss then
                    local prioBoss = CombatController.FindTopPriorityBoss()
                    if prioBoss then
                        CurrentTaskName = "BossesTask"
                        FunctionsHandler.BossesTask.Methods.Start:Call(prioBoss)
                        return
                    end
                end

                -- 2. Không có boss tối thượng -> Khóa cứng và tiếp tục hoàn thành dứt điểm quest hiện tại!
                if CurrentTaskName == "ColosseumPuzzle" and FunctionsHandler.ColosseumPuzzle and FunctionsHandler.ColosseumPuzzle.Initalized then
                    FunctionsHandler.ColosseumPuzzle.Methods.Start:Call(1)
                    return
                elseif CurrentTaskName == "KataFragTask" and Config.Hop.Enabled ~= false and FunctionsHandler.KataFragTask and FunctionsHandler.KataFragTask.Initalized then
                    FunctionsHandler.KataFragTask.Methods.Start:Call()
                    return
                elseif FunctionsHandler.LevelFarm and FunctionsHandler.LevelFarm.Initalized then
                    CurrentTaskName = "LevelFarm"
                    FunctionsHandler.LevelFarm.Methods.Start:Call(curQMob)
                    return
                end
            end

            if Config.YamiFruitFarm then
                local needRaidFruit = false
                local farmFragMode = tostring((Config and Config.Hop and Config.Hop.FarmFrag) or "Fruit"):lower()
                if farmFragMode ~= "cakeprince" and FunctionsHandler.RaidController and FunctionsHandler.RaidController.Initalized then
                    local okN, nRes = pcall(FunctionsHandler.RaidController.Methods.NeedsFragFarm.Call, FunctionsHandler.RaidController.Methods.NeedsFragFarm)
                    if okN and nRes then
                        local okF, fRes = pcall(FunctionsHandler.RaidController.Methods.GetRaidableFruit.Call, FunctionsHandler.RaidController.Methods.GetRaidableFruit)
                        if okF and not fRes then needRaidFruit = true end
                    end
                end
                local fruitTool, fruitCF = FindSpawnedFruitInMap(function(tool)
                    return (IsFruitToolOver1M(tool) or needRaidFruit) and not HasFruitInInventory(tool)
                end)
                if fruitTool and fruitCF then
                    local fruitName = fruitTool.Name
                    local fruitStatus=getgenv().YamiStatus
                    if not fruitStatus.PendingFruit or fruitStatus.PendingFruit.Instance~=fruitTool then
                        local baseName=fruitName:gsub("%s+Fruit$","")
                        local storedBefore=0
                        for _,item in ipairs(GetInventoryItems()) do
                            local base=item.Name:match("^(.-)%-%1$") or item.Name:match("^(.-)%-") or item.Name
                            if base==baseName then storedBefore=tonumber(item.Count) or 0;break end
                        end
                        fruitStatus.PendingFruit={Instance=fruitTool,Name=fruitName,
                            BaseName=baseName,StoredBefore=storedBefore,StartedAt=os.clock()}
                    end
                    SetTask("MainTask", "Collecting fruit: " .. fruitName)
                    fruitStatus.FruitTask = "Collecting " .. fruitName
                    TweenController.Create(fruitCF)
                    if CaculateDistance(fruitCF) < 15 then
                        task.wait(0.6)
                        if not fruitTool:IsDescendantOf(workspace) then StoreLooseFruits() end
                    end
                    return
                end
            end

            local activeTasks = (SeaIndex == 1 and TasksOrderSea1) or (SeaIndex == 2 and TasksOrderSea2) or TasksOrderSea3

            for _, W in ipairs(activeTasks) do
                local h = FunctionsHandler[W]
                if not h or not h.Initalized then
                    if not _registeredTaskCache[W] then
                        _registeredTaskCache[W] = true
                    end
                else
                    local k = h.Methods.Refresh
                    local X = h.Methods.Start
                    if k and X then
                        local ok, res = pcall(k.Call, k, false)
                        if not ok then
                            warn("[ Task Error ] Refresh " .. tostring(W) .. ": " .. tostring(res))
                            res = nil
                        end
                        ParsingTimes = ParsingTimes + 1
                        if res then
                            CurrentTaskName = W
                            local okStart, err = pcall(X.Call, X, res)
                            if not okStart then
                                warn("[ Task Error ] Start " .. tostring(W) .. ": " .. tostring(err))
                                if W == "LevelFarm" then return end
                            else
                                return
                            end
                        end
                    end
                end
            end
        end

        local taskOk, taskErr = pcall(RunTaskExecution)
        _G.TasksDataRunning = false
        if not taskOk then
            warn("[RefreshTasksData Error] " .. tostring(taskErr))
        end
    end
    getgenv().RefreshTasksData = RefreshTasksData
    pcall(AddPoint)
    pcall(function()
        if J and type(J) == "table" and J.RefreshQuest then
            J:RefreshQuest()
        end
    end)
    pcall(RefreshInventory)
    pcall(function()
        if Remotes and Remotes.CommE and Remotes.CommE.OnClientEvent then
            Remotes.CommE.OnClientEvent:Connect(function(...)
                local args = {...}
                if args[1] and string.find(tostring(args[1]), 'Item') then RefreshInventory() end
            end)
        end
    end)
    pcall(RefreshRace)
    pcall(function()
        game:GetService("Players").LocalPlayer.Idled:Connect(function()
            pcall(function()
                local char = game:GetService("Players").LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        end)
    end)

    QueueList = {}
    function NearbyHopHandler()
        if NearbyHopHandlerDebounce and os.time() - NearbyHopHandlerDebounce < 10 then return end
        NearbyHopHandlerDebounce = os.time()
        for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do
            if pl ~= game:GetService("Players").LocalPlayer then
                local k = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") and pl.Character.HumanoidRootPart.Position
                if k then
                    local W = QueueList[pl.Name]
                    if not W then
                        QueueList[pl.Name] = os.time()
                    else
                        if os.time() - W > 30 then
                            if CaculateDistance(k) < 100 then
                                Hop.A()
                                task.wait(5)
                            else
                                QueueList[pl.Name] = nil
                            end
                        end
                    end
                end
            end
        end
    end

    task.spawn(function()
        while task.wait(1) do
            if not _G.Stop then
                pcall(function()
                    local char = game:GetService("Players").LocalPlayer.Character
                    if char and char:FindFirstChildOfClass('Humanoid') and char.Humanoid.Sit then
                        char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
                pcall(RefreshPlayerData)
                if getgenv().Config and getgenv().Config.HopNearr then
                    pcall(NearbyHopHandler)
                end
            end
        end
    end)

    if getgenv()._KaitunMainTaskThread then
        pcall(function() task.cancel(getgenv()._KaitunMainTaskThread) end)
        getgenv()._KaitunMainTaskThread = nil
    end
    _G.TasksDataRunning = false

    getgenv()._KaitunMainTaskThread = task.spawn(function()
        while task.wait(.5) do
            if _G.Stop then break end
            getgenv()._KaitunLoopRunning = tick()
            if not getgenv().YamiPaused and LastIdling and os.time() - LastIdling > 300.0 then
                SetTask('MainTask', "Rejoining due idle in 10 min!")
                Hop.A()
            end
            if getgenv().YamiPaused then
                -- Keep the task thread alive so the UI can resume farming.
            elseif ScriptStorage.PlayerData.Level and ScriptStorage.PlayerData.Level > 0 then
                local J, r = xpcall(RefreshTasksData, debug.traceback)
                if not J then 
                    warn("[RefreshTasksData CRASH] " .. tostring(r))
                    task.wait(1) 
                end
            else
                pcall(RefreshPlayerData)
            end
        end
    end)

-- ========================================================
-- ANTIGRAVITY SURGICAL OVERRIDES (The Cloud Logic)
-- ========================================================
task.spawn(function()
    repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer
    local LP = game.Players.LocalPlayer
    local RunService = game:GetService("RunService")
    
    -- 1. FILE ISOLATION (Override readfile/writefile globally with idempotent pathing)
    local old_writefile = getgenv().__ORIGINAL_WRITEFILE or writefile
    local old_readfile  = getgenv().__ORIGINAL_READFILE or readfile
    local old_isfile    = getgenv().__ORIGINAL_ISFILE or isfile
    local old_delfile   = getgenv().__ORIGINAL_DELFILE or delfile
    getgenv().__ORIGINAL_WRITEFILE = old_writefile
    getgenv().__ORIGINAL_READFILE  = old_readfile
    getgenv().__ORIGINAL_ISFILE    = old_isfile
    getgenv().__ORIGINAL_DELFILE   = old_delfile

    local uid = tostring(LP.UserId)
    local function isolatePath(path)
        if not path or path == "fluent.lua" or path:find("fluent") then return path end
        if path:find(uid) or path:find(LP.Name) then return path end
        local ext_idx = path:find("%.[%w]+$")
        if ext_idx then
            return path:sub(1, ext_idx - 1) .. "_" .. uid .. path:sub(ext_idx)
        else
            return path .. "_" .. uid
        end
    end

    if old_writefile then
        getgenv().writefile = function(path, content)
            return old_writefile(isolatePath(path), content)
        end
    end
    if old_readfile then
        getgenv().readfile = function(path)
            return old_readfile(isolatePath(path))
        end
    end
    if old_isfile then
        getgenv().isfile = function(path)
            return old_isfile(isolatePath(path))
        end
    end
    if old_delfile then
        getgenv().delfile = function(path)
            return old_delfile(isolatePath(path))
        end
    end

    -- 2. DISABLE VIRTUAL INPUT MANAGER (Prevent cross-tab input bleed)
    getgenv().SendKey = function(...) return end
    if SendKey then SendKey = function(...) return end end

    -- 3. DUAL STREAM FAST ATTACK (Safe Validated Packets)
    getgenv().Config_FastAttackSpeed = 0.15
    getgenv().Config_BladeHitRadius  = 60
    
    local Net = game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Net")
    local RegisterAttack = Net:WaitForChild("RE/RegisterAttack", 15)
    local RegisterHit = Net:WaitForChild("RE/RegisterHit", 15)
    assert(RegisterAttack and RegisterAttack:IsA("RemoteEvent") and RegisterHit and RegisterHit:IsA("RemoteEvent"), "KaitunBF: combat remotes unavailable")
    
    local function GetAllBladeHits()
        local hits = {}
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return hits end
        for _, X in pairs(workspace.Enemies:GetChildren()) do
            if X:FindFirstChildOfClass('Humanoid') and X.Humanoid.Health > 0 then
                local eHrp = X:FindFirstChild("HumanoidRootPart")
                if eHrp and (eHrp.Position - hrp.Position).Magnitude <= getgenv().Config_BladeHitRadius then
                    table.insert(hits, X)
                end
            end
        end
        table.sort(hits,function(a,b)
            local ar=a:FindFirstChild("HumanoidRootPart")
            local br=b:FindFirstChild("HumanoidRootPart")
            local ap=ar and ar:FindFirstChild("FarmingPosition")~=nil
            local bp=br and br:FindFirstChild("FarmingPosition")~=nil
            if ap~=bp then return ap end
            return (ar.Position-hrp.Position).Magnitude<(br.Position-hrp.Position).Magnitude
        end)
        return hits
    end

    -- [UNIFIED FAST ATTACK HANDLED BY h:Attack & VIM]
    local function PerformPureHit() end
    if getgenv()._FA_Worker then
        pcall(function() task.cancel(getgenv()._FA_Worker) end)
        getgenv()._FA_Worker = nil
    end
    getgenv().__KaitunFastAttackStatus = { Sent = 0 }
    getgenv()._FA_Worker = task.spawn(function()
        -- Game modules must be required from the normal client script identity.
        local setIdentity = setthreadidentity or setidentity or set_thread_identity
        if setIdentity then setIdentity(2) end
        local globalOk,Global=pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("Global")) end)
        if not globalOk then Global=nil end
        local workerId=getgenv()._KaitunScriptId
        while workerId==getgenv()._KaitunScriptId do
            local spd = math.max(tonumber(getgenv().Config_FastAttackSpeed) or 0.15,0.15)
            task.wait(spd)
            local aura = getgenv().KaitunRaidAuraPulse
            if aura then
                local ok, err = pcall(aura)
                if not ok then
                    local status = getgenv().KaitunRaidAuraStatus
                    if status then status.Error = tostring(err) end
                end
            end
            if _G.FastAttack and (os.time() - _G.FastAttack <= 2) and not _G.ActiveMeleeQuest then
                local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local hits = GetAllBladeHits()
                    if #hits > 0 then
                        local hitsList = {}
                        local primaryPart = nil
                        for _, L in ipairs(hits) do
                            if #hitsList>=2 then break end
                            local eHrp = L:FindFirstChild("HumanoidRootPart")
                            local eHead = L:FindFirstChild("Head") or L.PrimaryPart or eHrp
                            if not primaryPart then primaryPart = eHead end
                            if eHrp then
                                table.insert(hitsList, {[1] = L, [2] = eHrp})
                            end
                        end
                        if primaryPart and #hitsList > 0 and os.clock()>=(getgenv().VapeNextAttackPacket or 0) then
                            getgenv().VapeNextAttackPacket=os.clock()+0.15
                            local ok, err = pcall(function()
                                RegisterAttack:FireServer(0.16, 1)
                                if Global and Global.SendHitsToServer then
                                    Global.SendHitsToServer(primaryPart, hitsList)
                                else
                                    RegisterHit:FireServer(primaryPart, hitsList)
                                end
                            end)
                            local status = getgenv().__KaitunFastAttackStatus
                            if ok then
                                status.Sent += 1
                                status.LastHits=#hitsList
                                status.Error = nil
                            else
                                status.Error = tostring(err)
                            end
                        end
                    end
                end
            end
        end
    end)

end)
-- =====================================================
-- V6: Smart Spawn Clustering + Dual-Anchor + Strict Y-Pin
-- =====================================================
;(function()
    local LP = game.Players.LocalPlayer
    local RS_SVC = game:GetService("RunService")
    local REP = game:GetService("ReplicatedStorage")
    local my_id = getgenv()._KaitunScriptId

    -- Kill old systems
    if getgenv().BringConnV4 then pcall(function() getgenv().BringConnV4:Disconnect() end) end
    if getgenv().BringConnV5 then pcall(function() getgenv().BringConnV5:Disconnect() end) end
    if getgenv().FA_S1 then pcall(function() task.cancel(getgenv().FA_S1) end) end
    if getgenv().FA_S2 then pcall(function() task.cancel(getgenv().FA_S2) end) end
    if getgenv().FA_S3 then pcall(function() task.cancel(getgenv().FA_S3) end) end

    -- ========= SMART ANCHOR CLUSTERING =========
    local CLUSTER_THRESHOLD = 200

    local function GetSmartAnchors(mobName)
        local folder = REP:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
        if not folder then return nil end
        local points = {}
        for _, child in pairs(folder:GetChildren()) do
            if tostring(child) == mobName then
                table.insert(points, child.CFrame.Position)
            end
        end
        if #points == 0 then return nil end
        if #points == 1 then return {points[1]} end

        -- Check if all within threshold
        local allClose = true
        for i = 1, #points do
            for j = i + 1, #points do
                if (points[i] - points[j]).Magnitude > CLUSTER_THRESHOLD then
                    allClose = false; break
                end
            end
            if not allClose then break end
        end

        local function centroid(pts)
            local s = Vector3.zero
            for _, pt in ipairs(pts) do s = s + pt end
            return s / #pts
        end

        if allClose then
            return { centroid(points) }
        end

        -- 2-cluster: farthest pair as seeds
        local seed1, seed2 = points[1], points[2]
        local maxDist = 0
        for i = 1, #points do
            for j = i + 1, #points do
                local d = (points[i] - points[j]).Magnitude
                if d > maxDist then maxDist = d; seed1 = points[i]; seed2 = points[j] end
            end
        end
        local c1, c2 = {}, {}
        for _, pt in ipairs(points) do
            if (pt - seed1).Magnitude <= (pt - seed2).Magnitude then
                table.insert(c1, pt)
            else
                table.insert(c2, pt)
            end
        end
        return { centroid(c1), centroid(c2) }
    end

    -- Cache anchors per mob
    local _anchorCache = {}
    local _anchorIndex = 1
    local _anchorTimer = os.time()
    local ANCHOR_ROTATE_INTERVAL = 60

    local function GetCurrentAnchor(mobName)
        if not _anchorCache[mobName] then
            _anchorCache[mobName] = GetSmartAnchors(mobName) or {}
        end
        local anchors = _anchorCache[mobName]
        if #anchors == 0 then return nil end
        if #anchors == 1 then return anchors[1] end
        -- Dual anchor: rotate every 60s
        if os.time() - _anchorTimer >= ANCHOR_ROTATE_INTERVAL then
            _anchorIndex = (_anchorIndex % #anchors) + 1
            _anchorTimer = os.time()
        end
        return anchors[_anchorIndex]
    end
    getgenv().GetCurrentAnchor = GetCurrentAnchor

    -- ========= BOSS BLACKLIST (KHÔNG BAO GIỜ GOM BOSS VÀO ĐÀN FARM) =========
    local BossBlacklist = {
        ["Ice Admiral"] = true,
        ["Awakened Ice Admiral"] = true,
        ["Saber Expert"] = true,
        ["The Gorilla King"] = true,
        ["Bobby"] = true,
        ["Mob Leader"] = true,
        ["Vice Admiral"] = true,
        ["Swan"] = true,
        ["Magma Admiral"] = true,
        ["Fishman Lord"] = true,
        ["Wysper"] = true,
        ["Thunder God"] = true,
        ["Cyborg"] = true,
        ["Don Swan"] = true,
        ["Greybeard"] = true,
        ["The Saw"] = true,
        ["Core"] = true
    }

    -- ========= CLEAR ATTACK ANIMATIONS =========
    local function ClearAttackAnimations()
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            local animator = hum:FindFirstChildOfClass("Animator") or hum
            local ok, tracks = pcall(animator.GetPlayingAnimationTracks, animator)
            if ok and tracks then
                for _, track in ipairs(tracks) do
                    local anim = track.Animation
                    local animId = anim and anim.AnimationId or ""
                    local name = (anim and anim.Name or ""):lower()
                    local tName = (track.Name or ""):lower()
                    if name:find("attack") or name:find("slash") or name:find("punch") or name:find("swing")
                        or tName:find("attack") or tName:find("slash") or tName:find("punch") or tName:find("swing")
                        or animId:find("attack") or animId:find("combat") then
                        pcall(track.Stop, track, 0)
                    end
                end
            end
        end
    end

    local function HookCharAnimations(char)
        if not char then return end
        local hum = char:WaitForChild("Humanoid", 5)
        local animator = hum and (hum:WaitForChild("Animator", 5) or hum)
        if animator then
            animator.AnimationPlayed:Connect(function(track)
                local anim = track.Animation
                local animId = anim and anim.AnimationId or ""
                local name = (anim and anim.Name or ""):lower()
                local tName = (track.Name or ""):lower()
                if name:find("attack") or name:find("slash") or name:find("punch") or name:find("swing")
                    or tName:find("attack") or tName:find("slash") or tName:find("punch") or tName:find("swing")
                    or animId:find("attack") or animId:find("combat") then
                    task.defer(function()
                        pcall(track.Stop, track, 0)
                    end)
                end
            end)
        end
    end
    if LP.Character then HookCharAnimations(LP.Character) end
    LP.CharacterAdded:Connect(HookCharAnimations)

    -- ========= STRICT GROUND-Y PIN & SMART BRING (CHỈ GOM QUÁI TRONG QUEST) =========
    local function GetActiveTargetName()
        -- 1. Ưu tiên mob mục tiêu đang thực sự bị tấn công
        if CombatController and CombatController._lastMobTarget and CombatController._lastMobTarget.Parent then
            local hum = CombatController._lastMobTarget:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local n = CombatController._lastMobTarget.Name
                if not BossBlacklist[n] then return n end
            end
        end
        -- 2. Quest mob
        local qMob = ParseCurrentQuest and ParseCurrentQuest()
        if qMob and qMob ~= "" then
            return qMob
        end
        return nil
    end

    if CombatController then
        CombatController.Grab = function(mobName)
            -- Handled centrally by BringConnV6 at 10Hz to prevent duplicate loop & physics spikes
            return
        end
    end

    local _lastBringV6 = 0
    local _lastSimRadius = 0
    local function ReleaseBroughtMob(mob)
        local root=mob:FindFirstChild("HumanoidRootPart")
        local hum=mob:FindFirstChildOfClass("Humanoid")
        local bp=root and root:FindFirstChild("FarmingPosition")
        if not bp then return end
        bp:Destroy()
        if hum and hum.Health>0 then
            hum.WalkSpeed=mob:GetAttribute("YamiWalkSpeed") or 16
            hum.JumpPower=mob:GetAttribute("YamiJumpPower") or 50
        end
    end
    if getgenv().BringConnV6 then pcall(function() getgenv().BringConnV6:Disconnect() end) end
    getgenv().BringConnV6 = RS_SVC.Heartbeat:Connect(function()
        if _G.Stop then return end
        if my_id and getgenv()._KaitunScriptId and (getgenv()._KaitunScriptId > my_id) then
            if getgenv().BringConnV6 then getgenv().BringConnV6:Disconnect() end
            return
        end
        if _G.ActiveMeleeQuest then return end
        local now = os.clock()
        if now - _lastBringV6 < 0.1 then return end
        _lastBringV6 = now

        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if (now - _lastSimRadius) > 2 then
            _lastSimRadius = now
            pcall(sethiddenproperty, LP, "SimulationRadius", math.huge)
            pcall(sethiddenproperty, LP, "MaxSimulationRadius", math.huge)
        end

        local inRaidGrab = (IsInRaid and IsInRaid()) or (CombatController and CombatController.RaidCenter ~= nil)
        local anchorPos = (inRaidGrab and CombatController and CombatController.RaidCenter and CombatController.RaidCenter.Position) or (CombatController and CombatController._fixedAnchorPos) or hrp.Position
        local tname = GetActiveTargetName()
        if not inRaidGrab and not tname then
            for _,mob in ipairs(workspace.Enemies:GetChildren()) do ReleaseBroughtMob(mob) end
            getgenv().YamiBringCount=0
            return
        end
        -- Quest, camp radius and floor raycast are invariant for this bring cycle.
        local anchorFloorY = CombatController and CombatController.GetAnchorFloorY and CombatController.GetAnchorFloorY(anchorPos) or anchorPos.Y
        local isQuestActive = (ParseCurrentQuest and ParseCurrentQuest() ~= nil) or false
        local maxGrabDist = inRaidGrab and 800 or math.min(300, CombatController.GetGrabRadius(tname, anchorPos, isQuestActive))
        local destY=inRaidGrab and anchorFloorY or math.max(anchorFloorY,hrp.Position.Y-14)
        local dest = Vector3.new(anchorPos.X, destY, anchorPos.Z)
        local maxLimit = inRaidGrab and 800 or 360

        local enemies=workspace.Enemies:GetChildren()
        table.sort(enemies,function(a,b)
            local ar=a:FindFirstChild("HumanoidRootPart")
            local br=b:FindFirstChild("HumanoidRootPart")
            local ad=ar and (ar.Position-anchorPos).Magnitude or math.huge
            local bd=br and (br.Position-anchorPos).Magnitude or math.huge
            if ar and ar:FindFirstChild("FarmingPosition") then ad-=40 end
            if br and br:FindFirstChild("FarmingPosition") then bd-=40 end
            return ad<bd
        end)
        local brought=0
        local selected={}
        for _, mob in ipairs(enemies) do
            -- Ships can have a NumberValue named Humanoid; only character Humanoids have Health.
            local mhum = mob:FindFirstChildOfClass("Humanoid")
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if mhum and mhum.Health > 0 and mhrp then
                local distToAnchor = (mhrp.Position - anchorPos).Magnitude
                local isTarget = false
                if inRaidGrab then
                    if distToAnchor <= 800 then isTarget = true end
                else
                    if BossBlacklist and BossBlacklist[mob.Name] and not (CombatController and CombatController.MobNameMatches and CombatController.MobNameMatches(mob.Name, tname)) then
                        continue
                    end
                    isTarget = (mob.Name == tname) or (CombatController and CombatController.MobNameMatches and CombatController.MobNameMatches(mob.Name, tname))
                end

                if isTarget then
                    local spawnPos = mob:GetAttribute("OldPosition")
                    if not spawnPos and mhrp then
                        spawnPos = mhrp.Position
                        mob:SetAttribute("OldPosition", spawnPos)
                    end
                    local spawnDistToAnchor = spawnPos and (spawnPos - anchorPos).Magnitude or distToAnchor
                    local distToPlayer = (mhrp.Position - hrp.Position).Magnitude

                    if distToAnchor <= maxGrabDist and (distToPlayer <= maxLimit or inRaidGrab) and (inRaidGrab or spawnDistToAnchor <= (maxGrabDist + 50)) and brought<2 then
                        brought+=1
                        selected[mob]=true
                        do
                            -- Anti-Ragdoll & Chống chìm đất
                            if mob:GetAttribute("YamiWalkSpeed")==nil then
                                mob:SetAttribute("YamiWalkSpeed",mhum.WalkSpeed>0 and mhum.WalkSpeed or 16)
                                mob:SetAttribute("YamiJumpPower",mhum.JumpPower>0 and mhum.JumpPower or 50)
                            end
                            if mhum.PlatformStand then mhum.PlatformStand = false end
                            if mhum.WalkSpeed ~= 0 then mhum.WalkSpeed = 0 end
                            if mhum.JumpPower ~= 0 then mhum.JumpPower = 0 end

                            if mhrp.CanCollide then mhrp.CanCollide=false end
                            if not mob:GetAttribute("KaitunLowPhysics") then
                                mob:SetAttribute("KaitunLowPhysics",true)
                                for _,pt in ipairs(mob:GetDescendants()) do
                                    if pt:IsA("BasePart") then pt.CanCollide=false end
                                end
                            end

                            local bp = mhrp:FindFirstChild("FarmingPosition")
                            if not bp then
                                bp = Instance.new("BodyPosition")
                                bp.Name = "FarmingPosition"
                                bp.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                                bp.P = 20000
                                bp.D = 1250
                                bp.Parent = mhrp
                            end
                            if bp.P~=20000 then bp.P=20000 end
                            if bp.D~=1250 then bp.D=1250 end
                            if (bp.Position - dest).Magnitude > 0.5 then
                                bp.Position = dest
                            end

                            -- BodyPosition already supplies damping; a second velocity solver fights it.
                            local bv=mhrp:FindFirstChild("FarmingVelocity")
                            if bv then bv:Destroy() end

                            local hd = (Vector2.new(mhrp.Position.X, mhrp.Position.Z) - Vector2.new(dest.X, dest.Z)).Magnitude
                            if (hd > 45 or math.abs(mhrp.Position.Y-dest.Y)>12)
                                and now-(mob:GetAttribute("YamiLastSnap") or 0)>0.75 then
                                mob:SetAttribute("YamiLastSnap",now)
                                mhrp.CFrame = CFrame.new(dest)
                                mhrp.Velocity = Vector3.zero
                            end
                        end
                    else
                        local bp=mhrp:FindFirstChild("FarmingPosition")
                        if bp then
                            bp:Destroy()
                            mhum.WalkSpeed=mob:GetAttribute("YamiWalkSpeed") or 16
                            mhum.JumpPower=mob:GetAttribute("YamiJumpPower") or 50
                        end
                    end
                else
                    local bp=mhrp:FindFirstChild("FarmingPosition")
                    if bp then
                        bp:Destroy()
                        mhum.WalkSpeed=mob:GetAttribute("YamiWalkSpeed") or 16
                        mhum.JumpPower=mob:GetAttribute("YamiJumpPower") or 50
                    end
                end
            end
        end
        for _,mob in ipairs(enemies) do
            if not selected[mob] then ReleaseBroughtMob(mob) end
        end
        getgenv().YamiBringCount=brought
    end)

    -- ========= QUEST + MELEE BYPASS =========
    -- Giu nguyen J.StartQuest da co day du logic huy tween cu, huy quest cu va reset anchor
    -- TweenToMeleeNPC duoc giu nguyen de dam bao khoang cach khi mua vo qua remote

    -- Buy remaining Sea 1 melees immediately
    task.spawn(function()
        local Rem = REP.Remotes
        local function TryBuy(remote, a1)
            local ok, res
            if a1 ~= nil then ok, res = pcall(function() return Rem.CommF_:InvokeServer(remote, a1) end)
            else ok, res = pcall(function() return Rem.CommF_:InvokeServer(remote) end) end
            print("[BUY] " .. remote .. " res=" .. tostring(res))
        end
        -- [LIGHTNING BOLT ĐÃ ĐƯỢC CHUYỂN HOÀN TOÀN VÀO LEVELFARM VỚI ĐỘ ƯU TIÊN TUYỆT ĐỐI TẠI LEVEL 1]
        -- Equip first available melee
        local priority = {"Black Leg", "Electro", "Fishman Karate"}
        for _, name in ipairs(priority) do
            local t = LP.Backpack:FindFirstChild(name) or (LP.Character and LP.Character:FindFirstChild(name))
            if t and LP.Character then LP.Character.Humanoid:EquipTool(t); break end
        end
    end)

    print("[V6] Anchors+Pin+FA live. id=" .. tostring(my_id or "0"))
end)()
-- Server reports are handled by HopApiReporter v3 above.
    function webhook()
        local statuswebhook     
        if getgenv().Config.Webhook.Url == "" then
            return
        end    

        local function getToolByToolTip(tooltip)
            local item = "None"
            pcall(function()
                for _, v in ipairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
                    if v:IsA("Tool") and (v.ToolTip == tooltip or (tooltip == "Melee" and v.Name == "Combat")) then item = v.Name end
                end
                if game.Players.LocalPlayer.Character then
                    for _, v in ipairs(game.Players.LocalPlayer.Character:GetChildren()) do
                        if v:IsA("Tool") and (v.ToolTip == tooltip or (tooltip == "Melee" and v.Name == "Combat")) then item = v.Name end
                    end
                end
            end)
            return item
        end

        local currentMelee = getToolByToolTip("Melee")
        local currentSword = getToolByToolTip("Sword")
        local currentGun = getToolByToolTip("Gun")
        local currentFruit = getToolByToolTip("Blox Fruit")

        local url = getgenv().Config.Webhook.Url
        local data = {
            ["username"] = "Yami - Best Kaitun Script", 
            ["avatar_url"] = "https://cdn.discordapp.com/attachments/1537499433573289984/1539678659680669716/58f149e9bf546c78ab84e78fcc3ec0c4.png?ex=6a8730fe&is=6a85df7e&hm=e8979c1e11e0e36c84cd550346d8e55d22c3078228149c83b60b2139c0aa170d&",
            ["embeds"] = {{
                ["title"] = "Kaitun Blox Fruit",
                ["description"] = "Name : " .. game.Players.LocalPlayer.Name ,
                ["color"] = 11986679,
                ["fields"] = {
                    {
                        ["name"] = " Levels ",
                        ["value"] = "```" .. tostring(game.Players.LocalPlayer.Data.Level.Value) .. "```",
                        ["inline"] = false
                    },
                    {
                        ["name"] = " Beli ",
                        ["value"] = "```" .. tostring(game.Players.LocalPlayer.Data.Beli.Value) .. "```",
                        ["inline"] = false
                    },
                    {
                        ["name"] = " Fragments ",
                        ["value"] = "```" .. tostring(game.Players.LocalPlayer.Data.Fragments.Value) .. "```",
                        ["inline"] = false  
                    },
                    {
                        ["name"] = " Sea ",
                        ["value"] = "```" .. tostring(GetSea()) .. "```",
                        ["inline"] = false
                    },
                    {
                        ["name"] = " Race ",
                        ["value"] = "```" .. tostring(game.Players.LocalPlayer.Data.Race.Value) .. "```",
                        ["inline"] = false
                    },
                    {
                        ["name"] = " Melee ",
                        ["value"] = "```" .. currentMelee .. "```",
                        ["inline"] = true
                    },
                    {
                        ["name"] = " Sword ",
                        ["value"] = "```" .. currentSword .. "```",
                        ["inline"] = true
                    },
                    {
                        ["name"] = " Gun ",
                        ["value"] = "```" .. currentGun .. "```",
                        ["inline"] = true
                    },
                    {
                        ["name"] = " Fruit ",
                        ["value"] = "```" .. currentFruit .. "```",
                        ["inline"] = true
                    }
                },
                ["footer"] = {
                    ["text"] = " https://discord.gg/NKUKRhUFNa  | " .. os.date("%H:%M:%S %d/%m/%Y")
                },
            }}
        }
        
        pcall(function()
            local jsonData = game:GetService("HttpService"):JSONEncode(data)
            local httpreq = (syn and syn.request) or http_request or request or (http and http.request)
            if not httpreq then
                warn(" Executor không có request() -> không gửi được webhook")
                return
            end
            local success, response = pcall(function()
                return httpreq({
                    Url = url,
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json"
                    },
                    Body = jsonData
                })
            end)

            if success then
            else
                warn(" Webhook error: " .. tostring(response))
            end
        end)
    end
task.spawn(function()
    while task.wait(120) do
        local ok, err = pcall(webhook)
        if not ok then
            warn("⚠️ webhook lỗi: " .. tostring(err))
        end
    end
end)
task.spawn(function()
    while task.wait(10) do
    local RS = game:GetService("ReplicatedStorage")
        pcall(function()
            -- Gửi lệnh quay, server tự check Beli và cooldown
            local args = {
    {
        Context = "Purchase",
        BoxName = "ZiolesGacha"
    }
}
game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Net"):WaitForChild("RF/GachaNetworkRF"):InvokeServer(unpack(args))
            task.wait(1)
            -- Sau khi quay thành công thì cất ngay lập tức
            if StoreLooseFruits then
                StoreLooseFruits()
            end
        end)
        task.wait(3600 * 2)
    end

end)
task.spawn(function()
    pcall(function()
        repeat task.wait(0.5) until game:IsLoaded() and game.Players.LocalPlayer and game.Players.LocalPlayer.Character
        local rs = game:GetService("ReplicatedStorage")
        local remotes = rs:WaitForChild("Remotes", 20)
        local redeemRemote = remotes and remotes:WaitForChild("Redeem", 20)
        if not redeemRemote then return end
        local _codes = {
            "SUB2GAMERROBOT_EXP1", "Sub2CaptainMaui", "Sub2Fer999", "Enyu_is_Pro",
            "Magicbus", "JCWK", "Starcodeheo", "Bluxxy", "kittgaming", "Axiore",
            "Sub2Daigrock", "Sub2NoobMaster123", "Sub2OfficialNoobie", "StrawHatMaine",
            "TheGreatAce", "TantaiGaming", "EASTEREXP", "KITT_RESET", "SUB2GAMERROBOT_RESET1",
            "Sub2UncleKizaru", "Bignews", "Fudd10", "fudd10_v2", "Chandler"
        }
        for _, code in ipairs(_codes) do
            pcall(function()
                local res = redeemRemote:InvokeServer(code)
                if res and res ~= "" then
                    print("[Startup Redeem] " .. code .. " -> " .. tostring(res))
                end
            end)
            task.wait(0.2)
        end
        warn("[Kaitun] Startup promo codes redeemed successfully!")
    end)
end)
pcall(function()
    if FunctionsHandler and FunctionsHandler.ExpRedeem and FunctionsHandler.ExpRedeem.Initalized then
        FunctionsHandler.ExpRedeem.Methods.Start:Call()
    end
end)
														if Config.Fruit.BuyInShop and not table.find(Config.Fruit.Fruit, game:GetService("Players").LocalPlayer.Data.DevilFruit.Value) then
															for _, v97 in pairs(Remotes.CommF_:InvokeServer("GetFruits", true)) do
																if v97.OnSale and v97.Name and table.find(Config.Fruit.Fruit, v97.Name) and ScriptStorage.PlayerData.Beli > v97.Price then
																	Remotes.CommF_:InvokeServer("PurchaseRawFruit", v97.Name)
																	Remotes.CommF_:InvokeServer("PurchaseRawFruit", true, v97.Name)
																end
															end
														end
