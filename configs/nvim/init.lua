-- ~/.config/nvim/init.lua

-- Leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Opciones generales
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true
opt.wrap = false
opt.ignorecase = true
opt.smartcase = true
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8
opt.updatetime = 250
opt.timeoutlen = 300

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Error al clonar lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPresione cualquier tecla para salir..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Configuración de Plugins con Lazy
require("lazy").setup({
  spec = {
    {
      "folke/snacks.nvim",
      priority = 1000,
      lazy = false,
      ---@type snacks.Config
      opts = {
        bigfile = { enabled = true },
        dashboard = { enabled = true },
        explorer = { enabled = true },
        indent = { enabled = true },
        input = { enabled = true },
        notifier = {
          enabled = true,
          timeout = 3000,
        },
        picker = { enabled = true },
        quickfile = { enabled = true },
        scope = { enabled = true },
        scroll = { enabled = true },
        statuscolumn = { enabled = true },
        words = { enabled = true },
        lazygit = { enabled = true },
        terminal = { enabled = true },
        zen = { enabled = true },
        scratch = { enabled = true },
      },
      keys = {
        -- Buscadores principales & Explorador
        { "<leader><space>", function() Snacks.picker.smart() end, desc = "Buscar archivos inteligente" },
        { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers abiertos" },
        { "<leader>/", function() Snacks.picker.grep() end, desc = "Buscar texto (Grep)" },
        { "<leader>:", function() Snacks.picker.command_history() end, desc = "Historial de comandos" },
        { "<leader>e", function() Snacks.explorer() end, desc = "Explorador de archivos" },
        
        -- Buscar (Find)
        { "<leader>ff", function() Snacks.picker.files() end, desc = "Buscar archivos" },
        { "<leader>fr", function() Snacks.picker.recent() end, desc = "Archivos recientes" },
        { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buscar buffers" },
        { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Buscar configs de Nvim" },
        { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Buscar archivos Git" },

        -- Grep
        { "<leader>sg", function() Snacks.picker.grep() end, desc = "Grep en proyecto" },
        { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buscar en buffer actual" },
        { "<leader>sB", function() Snacks.picker.grep_buffers() end, desc = "Grep en buffers abiertos" },
        { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Buscar palabra bajo el cursor", mode = { "n", "x" } },

        -- Git
        { "<leader>gg", function() Snacks.lazygit() end, desc = "Abrir Lazygit" },
        { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Ramas Git" },
        { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Log de Git" },
        { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Estado de Git" },
        { "<leader>gd", function() Snacks.picker.git_diff() end, desc = "Diff de Git" },
        { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Abrir en navegador Git", mode = { "n", "v" } },

        -- Utilidades
        { "<leader>z",  function() Snacks.zen() end, desc = "Alternar Modo Zen" },
        { "<leader>Z",  function() Snacks.zen.zoom() end, desc = "Alternar Zoom de ventana" },
        { "<leader>.",  function() Snacks.scratch() end, desc = "Buffer borrador (Scratch)" },
        { "<leader>S",  function() Snacks.scratch.select() end, desc = "Seleccionar buffer borrador" },
        { "<leader>n",  function() Snacks.notifier.show_history() end, desc = "Historial de notificaciones" },
        { "<leader>un", function() Snacks.notifier.hide() end, desc = "Ocultar notificaciones" },
        { "<leader>bd", function() Snacks.bufdelete() end, desc = "Cerrar buffer actual" },
        { "<leader>cR", function() Snacks.rename.rename_file() end, desc = "Renombrar archivo actual" },
        { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Ver atajos de teclado" },
        { "<leader>sh", function() Snacks.picker.help() end, desc = "Páginas de ayuda" },
        { "<leader>uC", function() Snacks.picker.colorschemes() end, desc = "Selector de colores" },

        -- Terminal
        { "<c-/>",      function() Snacks.terminal() end, desc = "Alternar Terminal" },
        { "<c-_>",      function() Snacks.terminal() end, desc = "Alternar Terminal" },

        -- Navegación de palabras/referencias LSP
        { "]]",         function() Snacks.words.jump(vim.v.count1) end, desc = "Siguiente referencia", mode = { "n", "t" } },
        { "[[",         function() Snacks.words.jump(-vim.v.count1) end, desc = "Referencia anterior", mode = { "n", "t" } },

        -- LSP con Snacks Picker
        { "gd",         function() Snacks.picker.lsp_definitions() end, desc = "Ir a definición" },
        { "gD",         function() Snacks.picker.lsp_declarations() end, desc = "Ir a declaración" },
        { "gr",         function() Snacks.picker.lsp_references() end, desc = "Referencias" },
        { "gI",         function() Snacks.picker.lsp_implementations() end, desc = "Ir a implementación" },
        { "gy",         function() Snacks.picker.lsp_type_definitions() end, desc = "Ir a tipo de definición" },
        { "<leader>ss", function() Snacks.picker.lsp_symbols() end, desc = "Símbolos LSP" },
      },
    },
  },
  defaults = {
    lazy = false,
    version = false,
  },
  install = {
    colorscheme = { "habamax" },
  },
  checker = {
    enabled = false,
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
