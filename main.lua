
-- KAI WORD SERVER
-- ServerScriptService > KaiWordServer

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local URL = "https://raw.githubusercontent.com/damzaky/kumpulan-kata-bahasa-indonesia-KBBI/master/list_1.0.0.txt"

local remote = ReplicatedStorage:FindFirstChild("KaiWordSearch")

if not remote then
    remote = Instance.new("RemoteFunction")
    remote.Name = "KaiWordSearch"
    remote.Parent = ReplicatedStorage
end

local words = {}
local total = 0
local loaded = false

local function loadDatabase()
    print("[KAI WORD] Mengunduh database...")

    local success, body = pcall(function()
        return HttpService:GetAsync(URL)
    end)

    if not success then
        warn("[KAI WORD] HTTP ERROR:", body)
        return
    end

    for line in body:gmatch("[^\r\n]+") do
        local word = line:match("^%s*([a-zA-Z]+)%s*$")

        if word then
            word = word:lower()

            if not words[word] then
                words[word] = true
                total += 1
            end
        end
    end

    loaded = true

    print("[KAI WORD] BERHASIL DIMUAT:", total, "KATA")
end

loadDatabase()

-- Susun kamus agar pencarian lebih cepat.
local sortedWords = {}

for word in pairs(words) do
    table.insert(sortedWords, word)
end

table.sort(sortedWords)

remote.OnServerInvoke = function(player, prefix, excludedWord)
    if not loaded then
        return {
            status = "loading",
            results = {}
        }
    end

    if typeof(prefix) ~= "string"
        or #prefix < 1
        or #prefix > 15 then
        return {
            status = "invalid",
            results = {}
        }
    end

    prefix = prefix:lower()

    if not prefix:match("^[a-z]+$") then
        return {
            status = "invalid",
            results = {}
        }
    end

    if typeof(excludedWord) ~= "string" then
        excludedWord = ""
    end

    -- Binary search untuk menemukan awal prefix.
    local low = 1
    local high = #sortedWords
    local first = #sortedWords + 1

    while low <= high do
        local mid = math.floor((low + high) / 2)

        if sortedWords[mid] >= prefix then
            first = mid
            high = mid - 1
        else
            low = mid + 1
        end
    end

    local results = {}

    for i = first, #sortedWords do
        local word = sortedWords[i]

        if word:sub(1, #prefix) ~= prefix then
            break
        end

        if word ~= excludedWord then
            table.insert(results, word)
        end

        if #results >= 30 then
            break
        end
    end

    return {
        status = "success",
        total = total,
        results = results
    }
end

print("[KAI WORD] Server siap.")
