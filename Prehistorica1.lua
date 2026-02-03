-- =================================================================
-- SCRIPT PARA BUSCAR ISLA PREHISTÃ“RICA EN BLOX FRUITS
-- CREADO PARA VENICE AI
-- COMPATIBLE CON DELTA EXECUTOR
-- =================================================================

-- Cargar la librerÃ­a de la interfaz de usuario (Kavo.UI)
-- La mayorÃ­a de los executors modernos como Delta ya la tienen incluida.
-- Si no funciona, podrÃ­as necesitar cargarla manualmente.
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()

-- Crear la ventana principal del script
local Window = Library.CreateLib("Buscador de Isla PrehistÃ³rica by Venice", "Ocean")

-- Crear las secciones (pestaÃ±as) del menÃº
local MainTab = Window:NewTab("Principal")
local MainSection = MainTab:NewSection("Control del Script")

-- Variables de estado
local isSearching = false
local boat = nil
local originalPosition = nil

-- FunciÃ³n para obtener una isla al azar del Peligro 1
local function getRandomDanger1Island()
    -- Lista de islas del Peligro 1 (Sea 1)
    local danger1Islands = {
        "Middletown",
        "Jungle",
        "Pirate Village",
        "Desert",
        "Frozen Village",
        "MarineFortress",
        "Colosseum"
    }
    local randomIndex = math.random(1, #danger1Islands)
    return danger1Islands[randomIndex]
end

-- FunciÃ³n principal de bÃºsqueda
local function searchForPrehistoricIsland()
    local player = game.Players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

    -- Guardar la posiciÃ³n original para poder volver si es necesario
    originalPosition = humanoidRootPart.CFrame

    -- Comprar un bote (el mÃ¡s barato, el "Boat")
    MainSection:UpdateLabel("Estado: Comprando bote...")
    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "Boat")
    wait(1) -- PequeÃ±a pausa para que el juego registre la compra

    -- Encontrar el bote en el workspace
    boat = workspace:FindFirstChild(player.Name .. "'s Boat")
    if not boat then
        -- A veces el nombre es diferente, buscamos por otros medios si es necesario
        for _, obj in pairs(workspace:GetChildren()) do
            if obj.Name:find(player.Name) and obj.Name:find("Boat") then
                boat = obj
                break
            end
        end
    end

    if not boat then
        Library.Notify("Error", "No se pudo encontrar el bote. AsegÃºrate de tener dinero.", "error")
        isSearching = false
        MainSection:UpdateToggle("Iniciar BÃºsqueda", false)
        return
    end

    -- Teletransportarse al bote
    humanoidRootPart.CFrame = boat:WaitForChild("VehicleSeat").CFrame
    
    -- Bucle infinito de navegaciÃ³n
    while isSearching do
        MainSection:UpdateLabel("Estado: Navegando por el Peligro 1...")

        -- Comprobar si la Isla PrehistÃ³rica estÃ¡ en el mapa
        local prehistoricIsland = workspace:FindFirstChild("PrehistoricIsland")
        
        if prehistoricIsland then
            -- Â¡La encontrÃ³! Detener la navegaciÃ³n y hacer TP.
            MainSection:UpdateLabel("Estado: Â¡Isla PrehistÃ³rica encontrada! Teletransportando...")
            Library.Notify("Â¡Ã‰xito!", "La Isla PrehistÃ³rica ha sido detectada. TeletransportÃ¡ndote allÃ­.", "success")
            humanoidRootPart.CFrame = prehistoricIsland:IslandOrigin.CFrame + Vector3.new(0, 50, 0) -- TP un poco arriba para no caer en el vacÃ­o
            
            -- Destruir el bote para limpiar
            if boat then
                boat:Destroy()
            end
            
            -- Detener el script
            isSearching = false
            MainSection:UpdateToggle("Iniciar BÃºsqueda", false)
            MainSection:UpdateLabel("Estado: BÃºsqueda finalizada. Â¡EstÃ¡s en la isla!")
            break
        end

        -- Si no la encuentra, navegar a una isla aleatoria del Peligro 1
        local targetIslandName = getRandomDanger1Island()
        local targetIsland = workspace.Map:Islands():FindFirstChild(targetIslandName)

        if targetIsland then
            -- Mover el bote hacia la isla aleatoria
            local targetPosition = targetIsland:IslandOrigin.Position
            local direction = (targetPosition - boat.PrimaryPart.Position).unit
            boat.Velocity = direction * 100 -- Velocidad de navegaciÃ³n
        end
        
        wait(5) -- Esperar 5 segundos antes de la prÃ³xima comprobaciÃ³n
    end

    -- Si el bucle se detiene por otra razÃ³n, limpiar
    if boat then
        boat:Destroy()
    end
    MainSection:UpdateLabel("Estado: En espera...")
end

-- === ELEMENTOS DEL MENÃš ===

-- Toggle para iniciar/detener la bÃºsqueda
MainSection:NewToggle("Iniciar BÃºsqueda", "Activa el buscador automÃ¡tico de la Isla PrehistÃ³rica.", function(state)
    isSearching = state
    if isSearching then
        -- Iniciar la bÃºsqueda en un hilo separado para no bloquear el script
        spawn(function()
            searchForPrehistoricIsland()
        end)
    else
        -- Detener la bÃºsqueda
        if boat then
            boat:Destroy()
        end
        MainSection:UpdateLabel("Estado: BÃºsqueda detenida por el usuario.")
    end
end)

-- Label para mostrar el estado actual
MainSection:NewLabel("Estado: En espera...")

-- BotÃ³n para cerrar el script
MainSection:NewButton("Cerrar Script", "Cierra la interfaz y detiene todo.", function()
    isSearching = false
    if boat then
        boat:Destroy()
    end
    Library:Destroy()
end)

-- NotificaciÃ³n inicial
Library.Notify("Script Cargado", "El buscador de Isla PrehistÃ³rica estÃ¡ listo. Usa el menÃº para comenzar.", "info")
