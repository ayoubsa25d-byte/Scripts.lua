-- [[ 🐉 BLOXFRUITBOY: DRAGON LEGEND & ESP EDITION 🐉 ]] --
-- مخصص لصيد فواكه التنين والفاكهة النادرة مع رؤية عبر الحوائط (ESP)

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source.lua"))()

local Window = Library:CreateWindow({
   Name = "BloxFruitBoy VIP | Dragon Edition",
   LoadingTitle = "جاري تحضير صائد التنانين...",
   LoadingSubtitle = "بواسطة مبرمج المستقبل",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "BloxFruitBoyConfig"
   }
})

-- إنشاء التبويبات
local MainTab = Window:CreateTab("Auto Farm", 4483362458)
local FruitTab = Window:CreateTab("Fruit Hunter & ESP", 4483362458)
local TeleportTab = Window:CreateTab("Teleport", 4483362458)

-- [1] ميزة صيد الفواكه الذكي (تجميع تلقائي)
FruitTab:CreateToggle({
   Name = "Auto Snatch All Fruits",
   CurrentValue = false,
   Flag = "FruitSnatcher",
   Callback = function(Value)
       getgenv().AutoSnatch = Value
       if Value then
           task.spawn(function()
               while getgenv().AutoSnatch do
                   task.wait(1)
                   pcall(function()
                       for _, fruit in pairs(game.Workspace:GetChildren()) do
                           if fruit:IsA("Tool") and (string.find(fruit.Name, "Fruit") or string.find(fruit.Name, "Dessert")) then
                               local char = game.Players.LocalPlayer.Character
                               if char and char:FindFirstChild("HumanoidRootPart") and fruit:FindFirstChild("Handle") then
                                   -- إشعار عند العثور على فاكهة
                                   Library:Notify({Title = "Fruit Found!", Content = "جاري جمع: " .. fruit.Name, Duration = 5})
                                   char.HumanoidRootPart.CFrame = fruit.Handle.CFrame
                                   firetouchinterest(char.HumanoidRootPart, fruit.Handle, 0)
                                   firetouchinterest(char.HumanoidRootPart, fruit.Handle, 1)
                               end
                           end
                       end
                   end)
               end
           end)
       end
   end,
})

-- [2] ميزة شراء الفاكهة عشوائياً (Gacha) للحصول على التنين
FruitTab:CreateButton({
   Name = "Random Fruit (Gacha)",
   Callback = function()
       game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Cousin","BuyFruit")
   end,
})

-- [[ ميزة الـ ESP الجديدة والمحسنة ]] --
-- ميزة رؤية الفواكه عبر الجدران وتحديدها بوضوح

-- وظيفة لإضافة الـ ESP لفاكهة واحدة
local function addESPToFruit(fruit)
    if not (string.find(fruit.Name, "Fruit") or string.find(fruit.Name, "Dessert")) then return end
    if not fruit:FindFirstChild("Handle") then return end

    -- إزالة الـ ESP القديم إذا وجد (لتجنب التكرار)
    if fruit.Handle:FindFirstChild("ESP_Adornment") then fruit.Handle.ESP_Adornment:Destroy() end

    -- إنشاء صندوق تسليط الضوء (BoxHandleAdornment)
    local espAdornment = Instance.new("BoxHandleAdornment")
    espAdornment.Name = "ESP_Adornment"
    espAdornment.Adornee = fruit.Handle
    espAdornment.AlwaysOnTop = true -- رؤية عبر الجدران
    espAdornment.ZIndex = 10 -- لضمان الظهور فوق كل شيء
    espAdornment.Size = Vector3.new(3, 3, 3) -- حجم الصندوق
    espAdornment.Color3 = Color3.fromRGB(0, 255, 0) -- لون أخضر افتراضي
    espAdornment.Transparency = 0.5 -- شفافية الصندوق
    espAdornment.Visible = getgenv().ESPEnabled or false -- التحكم بالظهور
    espAdornment.Parent = fruit.Handle

    -- تغيير لون الـ ESP بناءً على ندرة الفاكهة
    if string.find(fruit.Name, "Dragon") or string.find(fruit.Name, "T-Rex") then
        espAdornment.Color3 = Color3.fromRGB(255, 0, 0) -- لون أحمر للفواكه الأسطورية
    elseif string.find(fruit.Name, "Kitsune") or string.find(fruit.Name, "Mammoth") then
        espAdornment.Color3 = Color3.fromRGB(0, 0, 255) -- لون أزرق للفواكه الأسطورية الأخرى
    elseif string.find(fruit.Name, "Dough") or string.find(fruit.Name, "Spirit") then
        espAdornment.Color3 = Color3.fromRGB(255, 255, 0) -- لون أصفر للفواكه النادرة جداً
    end
end

-- وظيفة لتحديث الـ ESP في جميع الفواكه الموجودة
local function updateALLFruitESP()
    for _, fruit in pairs(game.Workspace:GetChildren()) do
        if fruit:IsA("Tool") then
            addESPToFruit(fruit)
        end
    end
end

-- زر تشغيل/إيقاف ميزة الـ Fruit ESP
FruitTab:CreateToggle({
   Name = "Enable Fruit ESP (View Through Walls)",
   CurrentValue = false,
   Flag = "FruitESP",
   Callback = function(Value)
       getgenv().ESPEnabled = Value
       -- تحديث الفواكه الموجودة حالياً
       for _, fruit in pairs(game.Workspace:GetChildren()) do
           if fruit:IsA("Tool") and fruit:FindFirstChild("Handle") and fruit.Handle:FindFirstChild("ESP_Adornment") then
               fruit.Handle.ESP_Adornment.Visible = Value
           end
       end
       -- إذا تم تفعيله ولم توجد فواكه في ESP، قم بالتحقق من جديد
       if Value then
           updateALLFruitESP()
       end
   end,
})

-- مراقبة ظهور فواكه جديدة وإضافة ESP لها تلقائياً
game.Workspace.ChildAdded:Connect(function(child)
    if child:IsA("Tool") and getgenv().ESPEnabled then
        task.wait(0.5) -- انتظام لضمان تحميل الملف بالكامل
        addESPToFruit(child)
    end
end)

-- تحديث الـ ESP عند بداية تشغيل السكربت (إذا تم تفعيله مسبقاً)
updateALLFruitESP()

-- [4] نظام المغناطيس (Magnet Farm)
MainTab:CreateToggle({
   Name = "Fast Magnet Farm",
   CurrentValue = false,
   Flag = "MagnetFarm",
   Callback = function(Value)
       getgenv().AutoFarm = Value
       if Value then
           task.spawn(function()
               while getgenv().AutoFarm do
                   task.wait(0.1)
                   pcall(function()
                       local char = game.Players.LocalPlayer.Character
                       for _, v in pairs(game.Workspace.Enemies:GetChildren()) do
                           if v:FindFirstChild("HumanoidRootPart") and v.Humanoid.Health > 0 then
                               if (v.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude < 100 then
                                   v.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
                                   v.HumanoidRootPart.CanCollide = false
                                   game:GetService("VirtualUser"):Button1Down(Vector2.new(0,0), game.Workspace.CurrentCamera.CFrame)
                               end
                           end
                       end
                   end)
               end
           end)
       end
   end,
})

-- [5] تبويب الانتقال (Teleport) لجزر الفاكهة
TeleportTab:CreateButton({
   Name = "Teleport to Sea 1 / 2 / 3",
   Callback = function()
       print("جاري التحضير للانتقال بين البحار...")
       Library:Notify({Title = "Not Ready", Content = "نظام الانتقال في مرحلة التطوير!", Duration = 3})
   end,
})

Library:Notify({Title = "Ready!", Content = "سكربت BloxFruitBoy Dragon VIP جاهز!", Duration = 5})
