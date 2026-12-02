local loaded = false

local function ensure_loaded()
    if loaded then
        return true
    end

    local ok, chat = pcall(require, "CopilotChat")
    if not ok then
        return false
    end

    chat.setup({
        model = "auto",
        tools = "copilot",
        trusted_tools = { "file", "glob", "grep", "buffer", "gitdiff" },
        window = {
            layout = "vertical",
            width = 0.4,
        },
    })
    loaded = true

    return true
end

local function cmd(command)
    return function()
        if ensure_loaded() then
            vim.w.cchat_cwd = vim.fn.getcwd()
            if vim.fn.mode():match("[vV\22]") then
                vim.cmd("normal! \27")
            end
            vim.cmd(command)
        end
    end
end

local map = vim.keymap.set

map({ "n", "v" }, "<leader>pp", cmd("CopilotChatToggle"), { desc = "Copilot Chat: [T]oggle" })
map("n", "<leader>pr", cmd("CopilotChatReset"), { desc = "Copilot Chat: [R]eset" })
map("n", "<leader>pm", cmd("CopilotChatModels"), { desc = "Copilot Chat: [M]odels" })
map({ "n", "v" }, "<leader>pa", cmd("CopilotChatPrompts"), { desc = "Copilot Chat: Prompt [A]ctions" })
map("v", "<leader>pe", cmd("CopilotChatExplain"), { desc = "Copilot Chat: [E]xplain" })
map("v", "<leader>pv", cmd("CopilotChatReview"), { desc = "Copilot Chat: Re[V]iew" })
map("v", "<leader>pf", cmd("CopilotChatFix"), { desc = "Copilot Chat: [F]ix" })
map("v", "<leader>pt", cmd("CopilotChatTests"), { desc = "Copilot Chat: [T]ests" })
map("n", "<leader>pc", cmd("CopilotChatCommit"), { desc = "Copilot Chat: [C]ommit message" })
