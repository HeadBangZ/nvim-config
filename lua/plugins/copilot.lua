local version = tostring(vim.version())

local function get_client()
    return vim.lsp.get_clients({ name = "copilot", bufnr = 0 })[1]
end

local function sign_in()
    local client = get_client()
    if not client then
        vim.notify("Copilot: not attached to this buffer", vim.log.levels.WARN)
        return
    end

    client:request("signIn", vim.empty_dict(), function(err, result)
        if err then
            vim.notify("Copilot: " .. err.message, vim.log.levels.ERROR)
            return
        end

        if result.status == "AlreadySignedIn" then
            vim.notify("Copilot: already signed in as " .. result.user)
            return
        end

        if result.command then
            vim.fn.setreg("+", result.userCode)
            vim.notify("Copilot: code " .. result.userCode .. " copied to clipboard, finish sign-in in the browser")
            client:exec_cmd(result.command, { bufnr = 0 }, function(cmd_err, cmd_result)
                if cmd_err then
                    vim.notify("Copilot: " .. cmd_err.message, vim.log.levels.ERROR)
                elseif cmd_result and cmd_result.status == "OK" then
                    vim.notify("Copilot: signed in as " .. cmd_result.user)
                end
            end)
        end
    end)
end

local function sign_out()
    local client = get_client()
    if client then
        client:request("signOut", vim.empty_dict(), function()
            vim.notify("Copilot: signed out")
        end)
    end
end

vim.lsp.config("copilot", {
    cmd = { "copilot-language-server", "--stdio" },
    -- Only attach to normal file buffers (skip oil, terminals, etc.)
    root_dir = function(bufnr, on_dir)
        if vim.bo[bufnr].buftype == "" then
            on_dir(vim.fs.root(bufnr, ".git") or vim.fn.getcwd())
        end
    end,
    init_options = {
        editorInfo = { name = "Neovim", version = version },
        editorPluginInfo = { name = "Neovim", version = version },
    },
    settings = {
        telemetry = { telemetryLevel = "off" },
    },
})
vim.lsp.enable("copilot")

vim.lsp.inline_completion.enable()

vim.api.nvim_create_user_command("CopilotSignIn", sign_in, { desc = "Copilot: sign in" })
vim.api.nvim_create_user_command("CopilotSignOut", sign_out, { desc = "Copilot: sign out" })

local map = vim.keymap.set

map("i", "<Tab>", function()
    if not vim.lsp.inline_completion.get() then
        return "<Tab>"
    end
end, { expr = true, desc = "Copilot: accept suggestion" })
map("i", "<M-]>", function() vim.lsp.inline_completion.select({ count = 1 }) end, { desc = "Copilot: next suggestion" })
map("i", "<M-[>", function() vim.lsp.inline_completion.select({ count = -1 }) end, { desc = "Copilot: prev suggestion" })
map("n", "<leader>tc", function()
    vim.lsp.inline_completion.enable(not vim.lsp.inline_completion.is_enabled())
end, { desc = "Copilot: [T]oggle" })
