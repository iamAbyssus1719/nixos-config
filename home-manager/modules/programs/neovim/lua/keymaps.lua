
local map = vim.keymap.set

map("n", "<leader>w", "<cmd>w<CR>", { desc = "Guardar" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Salir" })
map("n", "<leader>e", "<cmd>Neotree toggle<CR>", { desc = "Explorador" })

map("n", "<C-s>", "<cmd>w<CR>", { desc = "Guardar archivo" })
map("i", "<C-s>", "<Esc><cmd>w<CR>a", { desc = "Guardar archivo" })

map("n", "<C-p>", "<cmd>Telescope find_files<CR>", { desc = "Buscar archivos" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Buscar texto" })

map("n", "<Tab>", "<cmd>BufferLineCycleNext<CR>", { desc = "Siguiente archivo" })
map("n", "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Archivo anterior" })

map("n", "<leader>x", "<cmd>BufferLineCloseOthers<CR>", { desc = "Cerrar otros archivos" })

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Quitar búsqueda" })
