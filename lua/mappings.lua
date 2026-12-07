-- Local variavles for cleaner code
local map = vim.keymap.set
local api = vim.api

-- Easy mappings for one click command access
map("n", ";", ":", { desc = "CMD enter command mode" })
map({"n", "v"}, ",", ":", { desc = "CMD enter command mode" })

-- Easier ESC (can also map your CAPS LOCK to ESC on OS level with this command: 'setxkbmap -option caps:escape')
map({ "i", "s" }, "jk", "<ESC>")
map({ "i", "s" }, "kj", "<ESC>")

-- Great way to manager your copy and pasting, by default the system clipboard is not synced with vim default register, but we
-- are gonna map all the copying straight to the clipboard, but the pasting is not connected to clipboard, if we need to paste something from
-- clipboard, we can do so with <CS-v> while we can also use the default vim register for in buffer actions like 'dd'
map({ "n", "v" }, "y", '"+y', { noremap = true, silent = true })
map("n", "Y", '"+Y', { noremap = true, silent = true })
map("i", "<C-v>", "<C-r>+", { noremap = true, silent = true })

-- Fast solution for selecting everything in current buffer, also copying everything from the buffer
map({ "n" }, "<C-a>", "<Esc>ggVG$", { noremap = true, silent = true, desc = "Select all" })
map("n", "<C-c>", "<cmd>%y+<CR>", { desc = "general copy whole file" })

-- Fast solution for replacing everything in a file or replacing just the highlighted part
map("n", "<C-q>", "ggVG\"+p", { noremap = true, silent = true, desc = "Replace all" })
map("v", "<C-q>", '"+p', { noremap = true, silent = true, desc = "Replace selected" }) -- This one is great because the text you replace goes to your clipboard, so it's like swapping places

-- The best type of terminal is the one you can toggle, and you can do it with this mapping. If you want to exit terminal input you use <C-x> than you
-- can use <C-h/j/k/l> to move around between windows like usual
map({ "n", "t" }, "<CS-j>", function()
  require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
end, { desc = "terminal toggleable horizontal term" })

local term_buf
local term_win

map({"n", "t"}, "<C-,>", function()
  if term_win and api.nvim_win_is_valid(term_win) then
    -- if terminal visible, hide it
    api.nvim_win_hide(term_win)
    term_win = nil
  else
    -- if buffer exists, show it; else create new terminal
    if term_buf and api.nvim_buf_is_valid(term_buf) then
      vim.cmd("20split")
      term_win = api.nvim_get_current_win()
      api.nvim_win_set_buf(term_win, term_buf)
      vim.cmd("startinsert")
    else
      vim.cmd("20split | terminal")
      term_win = api.nvim_get_current_win()
      term_buf = api.nvim_get_current_buf()
      vim.bo[term_buf].buflisted = false -- make the terminal unlisted so it won't appear in bufferline
      vim.b[term_buf].my_custom_terminal = true  -- This is a custom variable, we will use it as an identifier
      vim.cmd("startinsert")
    end
  end
end, { noremap = true, silent = true })
-- Auto insert mode when focusing on terminal matching Vim functionality, we specifically target the my_custom_terminal variable set above
-- since applying it to all terminals can be frustrating (for example it will mess up your workflow in Compiler terminals)
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    if vim.bo.buftype == "terminal" and vim.b.my_custom_terminal then
      vim.schedule(function()
        vim.cmd("startinsert")
      end)
    end
  end,
})
map("t", "<C-x>", "<C-\\><C-N>", { desc = "terminal escape terminal mode" })

-- Fast solution for moving a single line
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Faster way of moving a block of lines
map("n", "<", "<<")
map("n", ">", ">>")

-- If you wanna use this you can keep it (don't be a pussy, use :w)
map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- Similar to i3 movements but with CTRL, you can change it with 'A' for alt, but i personaly already use Alt for i3 config
map("n", "<C-h>", "<C-w>h", { desc = "switch window left" })
map("n", "<C-l>", "<C-w>l", { desc = "switch window right" })
map("n", "<C-j>", "<C-w>j", { desc = "switch window down" })
map("n", "<C-k>", "<C-w>k", { desc = "switch window up" })

-- Easier movement in insert mode for quick adjustments
map("i", "<C-h>", "<Left>", { desc = "move left" })
map("i", "<C-l>", "<Right>", { desc = "move right" })
map("i", "<C-j>", "<Down>", { desc = "move down" })
map("i", "<C-k>", "<Up>", { desc = "move up" })

-- Break undo blocks on space and Enter in insert mode, game-changer honestly
map('i', ' ', '<C-G>u ', { noremap = true, silent = true })
-- map('i', '<CR>', '<C-G>u<CR>', { noremap = true, silent = true }) -- THIS SHIT doesn't work, if anyone figures out why please make a pull request or open an issue
                                                                  -- Like it literally works for everything else but <CR>, maybe it't getting overwritten by something but
                                                                  -- :verbose map <CR> shows nothing i honestly don't know
-- map('i', '<Esc>', '<C-G>u<Esc>', { noremap = true, silent = true })
-- map('i', '<C-c>', '<C-G>u<Esc>', { noremap = true, silent = true })
-- map('i', 'jk', '<C-G>u<Esc>', { noremap = true, silent = true })
-- map('n', 'o', 'g<C-G>uo', { noremap = true, silent = true }) -- This messes up the LuaSnip
-- map('n', 'O', 'g<C-G>uO', { noremap = true, silent = true }) -- This too, don't use it if you like autocompletions

-- When you wanna remove the highlights after searching
vim.keymap.set('n', '<Esc>', ':noh<CR>', { noremap = true, silent = true })

-- This is for compiling your base46 theme, this should be called every time you change nvconfig.lua file
vim.keymap.set('n', '<Leader>bc', ':lua require("base46").compile(); require("base46").load_all_highlights()<CR>', { noremap = true, silent = true, desc = "Compile Base46 Theme" })

-- Resize Mode in Neovim (like i3 Super+R)
local resize_mode = false

function _G.toggle_resize_mode()
  if resize_mode then
    resize_mode = false
    vim.cmd('echo "Resize mode OFF"')
    vim.keymap.del('n', 'h')
    vim.keymap.del('n', 'j')
    vim.keymap.del('n', 'k')
    vim.keymap.del('n', 'l')

    -- Reapply the original <Esc> mapping
    vim.keymap.set('n', '<Esc>', ':noh<CR>', { noremap = true, silent = true })
  else
    resize_mode = true
    vim.cmd('echo "Resize mode ON (h/j/k/l to resize, press <Esc> to exit)"')

    -- Swapped h and l because I'm primarily on the main pane when moving left and right so it's inverted
    vim.keymap.set('n', 'l', ':vertical resize -10<CR>', { silent = true })
    vim.keymap.set('n', 'h', ':vertical resize +10<CR>', { silent = true })
    vim.keymap.set('n', 'k', ':resize +5<CR>', { silent = true })
    vim.keymap.set('n', 'j', ':resize -5<CR>', { silent = true })

    -- Override the original Esc mapping
    vim.keymap.set('n', '<Esc>', function()
      _G.toggle_resize_mode()
    end, { silent = true })
  end
end

vim.keymap.set('n', '<leader>we', ':lua toggle_resize_mode()<CR>', { desc = 'Toggle Resize Mode (Window Edit)' })

-- This makes your screen center when reaching the bottom of the file
vim.keymap.set("n", "G", "Gzz", { desc = "Go to bottom centered" })

-- Move and replace in visual mode (stolen from Primeagen)
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Append lines from below without moving the cursor
vim.keymap.set("n", "J", "mzJ`z")

-- Search and replace visually selected text
vim.keymap.set("v", "Q", function()
    -- get the selected text via visual marks
    local _, ls, cs = unpack(vim.fn.getpos("v"))
    local _, le, ce = unpack(vim.fn.getpos("."))
    -- exit visual mode first then feed the command
    local selection = vim.api.nvim_buf_get_text(0, ls - 1, cs - 1, le - 1, ce, {})[1]
    -- escape all special regex characters including dot
    local escaped = vim.fn.escape(selection, "/\\^$.*+?()[]{}|~")
    -- build keys separately so termcodes are all replaced correctly
    local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
    local left = vim.api.nvim_replace_termcodes("<Left><Left>", true, false, true)
    vim.api.nvim_feedkeys(esc .. ":%s/" .. escaped .. "//g" .. left, "t", false)
end, { desc = "Search and replace visually selected" })

-- Jump list forward jump is by default mapped to <C-i>,
-- but since most terminals map <C-i> to same ASCII as TAB,
-- we need to move it to something else
map("n", "<C-p>", "<C-i>")

-- Copy the current line while in insert mode, paste it under and move to the same cursor location on the new line
map("i", "<C-b>", "<Esc>mzYp`zja")

-- Copy names and contents of all listed buffers to clipboard
local function copy_all_buffer_contents()
  local parts = {}
  local bufs = vim.api.nvim_list_bufs()
  local count = 0

  for _, id in ipairs(bufs) do
    if vim.fn.buflisted(id) == 1 then
      local name = vim.api.nvim_buf_get_name(id)
      if name == "" then
        name = "[No Name]"
      else
        name = vim.fn.fnamemodify(name, ":.")
      end
      local lines = vim.api.nvim_buf_get_lines(id, 0, -1, false)
      local content = table.concat(lines, "\n")
      table.insert(parts, name .. "\n" .. content)
      count = count + 1
    end
  end

  local result = table.concat(parts, "\n\n")
  vim.fn.setreg("+", result)
  vim.notify("Copied " .. count .. " buffer(s) to clipboard", vim.log.levels.INFO)
end

vim.keymap.set("n", "<leader>cp", copy_all_buffer_contents, { desc = "Copy all buffer names + contents" })

vim.keymap.set("n", "<leader>rc", function()
  local prefix = vim.trim(vim.bo.commentstring:match("^(.-)%%s") or "")
  if prefix == "" then return end
  local line = vim.api.nvim_get_current_line()
  local start = line:find(prefix, 1, true) -- plain find, no pattern escaping needed
  if not start then return end
  local new = line:sub(1, start - 1):gsub("%s+$", "")
  vim.api.nvim_set_current_line(new)
end, { desc = "Remove comment in current line" })

vim.keymap.set({ "n" }, "j", "gj")
vim.keymap.set({ "n" }, "k", "gk")
