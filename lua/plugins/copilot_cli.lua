local state = {
    win = nil,
    buf = nil,
}

local function get_float_config()
    local width = math.floor(vim.o.columns * 0.8)
    local height = math.floor(vim.o.lines * 0.8)

    return {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        style = "minimal",
        border = "single",
    }
end

local function close_float()
    if state.win and vim.api.nvim_win_is_valid(state.win) then
        vim.api.nvim_win_close(state.win, true)
    end
    state.win = nil
end

local function toggle()
    if state.win and vim.api.nvim_win_is_valid(state.win) then
        close_float()
        return
    end

    if state.buf and not vim.api.nvim_buf_is_valid(state.buf) then
        state.buf = nil
    end

    if not state.buf and vim.fn.executable("copilot") ~= 1 then
        vim.notify("Copilot CLI not found. Install it with: npm install -g @github/copilot", vim.log.levels.ERROR)
        return
    end

    local is_new = not state.buf
    if is_new then
        state.buf = vim.api.nvim_create_buf(false, true)
    end

    state.win = vim.api.nvim_open_win(state.buf, true, get_float_config())
    vim.wo[state.win].winhighlight = "FloatBorder:Function"
    vim.wo[state.win].number = false
    vim.wo[state.win].relativenumber = false
    vim.wo[state.win].signcolumn = "no"

    if is_new then
        local buf = state.buf
        vim.api.nvim_create_autocmd("TermClose", {
            buffer = buf,
            once = true,
            callback = function()
                close_float()
                state.buf = nil
                vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(buf) then
                        vim.api.nvim_buf_delete(buf, { force = true })
                    end
                end)
            end,
        })

        local job = vim.fn.jobstart({ "copilot" }, { term = true, cwd = vim.fn.getcwd() })
        if job <= 0 then
            close_float()
            state.buf = nil
            vim.api.nvim_buf_delete(buf, { force = true })
            vim.notify("Failed to start Copilot CLI", vim.log.levels.ERROR)
            return
        end
    end

    vim.cmd("startinsert")
end

vim.api.nvim_create_user_command("CopilotCli", toggle, { desc = "Copilot CLI: toggle terminal" })
vim.keymap.set("n", "<leader>acp", toggle, { desc = "Copilot CLI: [T]oggle" })
