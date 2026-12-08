local function get_buf_number()
  return vim.fn.bufnr()
end

local window = function()
    return vim.api.nvim_win_get_number(0)
end

local get_width = function()
  return vim.o.columns / 4 * 3
end

return {
  {
    "kylechui/nvim-surround",
    version = "^3.0.0",
    event = "VeryLazy",
    config = function()
        require("nvim-surround").setup({
        })
    end
  },
  {
  'projekt0n/github-nvim-theme',
  name = 'github-theme',
  lazy = false,
  priority = 1000, -- Load the theme before other plugins.
  config = function()
    local specs = {
      all = {
        syntax = {
          string = '#98C379',
          module = '#ECBE7B',
          keyword = '#D8B45B',
          trailing = '#E69728',
        },
      }
    }
    local groups = {
      all = {
        String = { fg = 'syntax.string' },
        Keyword = { fg = 'syntax.keyword', style = 'bold' },
        Function = { link = '@variable' },
        ['@module'] = { fg = 'syntax.module', style = 'bold' },
        TrailingWhitespace = { bg = 'syntax.trailing' }
      }
    }
    require('github-theme').setup({
      options = {
        styles = {
        }
      }, specs = specs, groups = groups
    })

    vim.cmd('colorscheme github_dark')
    local function fix_terminal_colors()
      vim.g.terminal_color_0 = '#6e7681' -- originally #0d1117
      vim.g.terminal_color_8 = '#8b949e' -- originally #161b22，ANSI 90m
    end

    fix_terminal_colors()
    vim.api.nvim_create_autocmd('ColorScheme', {
      callback = fix_terminal_colors,
    })

  end,
  },
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      local custom_gruvbox = require'lualine.themes.gruvbox'
      custom_gruvbox.visual.c.bg = custom_gruvbox.normal.c.bg
      custom_gruvbox.visual.c.fg = custom_gruvbox.normal.c.fg
      custom_gruvbox.command.c.bg = custom_gruvbox.normal.c.bg
      custom_gruvbox.command.c.fg = custom_gruvbox.normal.c.fg
      custom_gruvbox.insert.c.bg = custom_gruvbox.normal.c.bg
      custom_gruvbox.insert.c.fg = custom_gruvbox.normal.c.fg

      local active_clock = require("active_clock")

      active_clock.setup({
        idle_seconds = 5,
        frames = {
          "ᕕ( ᐛ )ᕗ",
          "ᕗ( ᐛ )ᕕ",
        },

        idle_frame = "(-_-) zZ",
        pressure_window_seconds = 10 * 60,
        show_pressure_window_breakdown = false,
      })

      require('lualine').setup({
        icons_enabled = false,
        sections = {
          lualine_a = {
            {'mode'}
          }
          ,
          lualine_b = {
            'branch', {'tabs', mode = 2, max_length=get_width}
          },
          lualine_c = {},
          lualine_x = {
            {
              active_clock.component,
              color = {
                gui = "bold",
              },
            },
            'encoding', 'fileformat', 'filetype'
          },
          lualine_y = {
            'progress'
          },
          lualine_z = {'location', get_buf_number,},
        },
        inactive_sections = {
          lualine_a = {}
        },
        options = {
          theme = require 'lualine.themes.base16',
          component_separators = { left = '|', right = '|'},
          section_separators = { left = '', right = ''},
          globalstatus = true,
          disabled_filetypes = {
            winbar = {'dap-view', 'dap-repl'},
          },
        },
        winbar = {
          lualine_b = {window},
          lualine_c = {'diagnostics', {'filename', path=3}, 'diff'},
        },
        inactive_winbar = {
          lualine_b = {window},
          lualine_c = {'filename'},
        },
      })
    end,
  },
  {
    'smoka7/hop.nvim', version = "*", opts = { keys = 'etovxqpdygfblzhckisuran'},
    config = function(_, opts)
      local hop = require('hop')
      hop.setup(opts)

      vim.keymap.set('n', '<leader>h', ":HopWord<CR>", {remap=true})
      vim.keymap.set('n', '<leader>j', ":HopWordMW<CR>", {remap=true})
    end,
  },
  {
    'windwp/nvim-autopairs',
    event = "InsertEnter",
    config = true,
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
      "mrbjarksen/neo-tree-diagnostics.nvim",
    },
    lazy = false, -- Neo-tree handles lazy loading.
    ---@module "neo-tree"
    ---@type neotree.Config?
    opts = {
    },
    config = function()
      vim.keymap.set("n", "<leader>e", ":Neotree filesystem toggle left<CR>", {})
      vim.keymap.set("n", "<leader>ob", ":Neotree buffers reveal float<CR>", {})
      vim.keymap.set("n", "<leader>og", ":Neotree git_status reveal float<CR>", {})
      require("neo-tree").setup({
          filesystem = {
            follow_current_file = {
              enabled = true,
              leave_dirs_open = false,
            },
          },
          sources = {
            "filesystem",
            "buffers",
            "git_status",
            "diagnostics",
          },
      })
    end,
  },
  {
    "arusuki/multiple-cursors.nvim",
    version = "*",  -- Use the latest tagged version
    opts = {
        custom_key_maps = {
          {"n", "<Leader>|", function() require("multiple-cursors").align() end},
        },
    },  -- This causes the plugin setup function to be called
    keys = {
      {"<C-Up>", "<Cmd>MultipleCursorsAddUp<CR>", mode = {"n", "i", "x"}, desc = "Add cursor and move up"},
      {"<C-Down>", "<Cmd>MultipleCursorsAddDown<CR>", mode = {"n", "i", "x"}, desc = "Add cursor and move down"},
      {"<Leader>d", "<Cmd>MultipleCursorsAddJumpNextMatch<CR>", mode = {"n", "x"}, desc = "Add cursor and jump to next cword"},
    },
  },
  {
    "sindrets/winshift.nvim",
    config = function()
      vim.keymap.set('n', '<C-W><C-U>', '<Cmd>WinShift<CR>')
    end
  },
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      file_with_line = {
        create_list_item = function()
          local file_path = vim.fn.expand("%:p") -- Absolute file path
          local line_number = vim.fn.line(".")

          if file_path == "" then
            return nil
          end

          return {
            value = file_path .. ":" .. line_number,
            context = { file_path = file_path, line_number = line_number },
          }
        end,

        select = function(list_item)
          if not list_item then
            return
          end
          vim.cmd({
            cmd = "edit",
            args = { list_item.context.file_path },
            magic = { file = false, bar = false },
          })
          local line = math.min(list_item.context.line_number, vim.api.nvim_buf_line_count(0))
          vim.api.nvim_win_set_cursor(0, { line, 0 })
        end,
      },
    },
    config = function(_, opts)
      local harpoon = require("harpoon")
      harpoon:setup(opts)
      vim.keymap.set("n", "<leader>ma", function()
        harpoon:list("file_with_line"):add()
      end, { desc = "Harpoon: add file and line" })
      vim.keymap.set("n", "<leader>ml", function()
        harpoon.ui:toggle_quick_menu(harpoon:list("file_with_line"))
      end, { desc = "Harpoon: file and line list" })
    end
  },
  {
    "michaeljsmith/vim-indent-object",
  },
  {
    "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local fzf = require("fzf-lua")
      local grep = require("config.fzf-grep")
      local util = require("util")
      util.vars.rg_args = util.vars.rg_args or {}
      fzf.setup({
        files = { hidden = false, winopts = { row = 1, width = 1, height = 0.4 } },
        grep = { winopts = { row = 1, width = 1, height = 0.4 } },
        fzf_opts = {
          ["--history"] = vim.fn.stdpath("data") .. "/fzf-lua-history",
        },
        keymap = {
          fzf = {
            ["ctrl-p"] = "up",
            ["ctrl-n"] = "down",
            ["up"] = "previous-history",
            ["down"] = "next-history",
            ["ctrl-up"] = "previous-history",
            ["ctrl-down"] = "next-history",
          },
        },
        winopts = {
          on_create = function()
            vim.keymap.set("t", "<C-r>", [['<C-\><C-N>"'.nr2char(getchar()).'pi']], {
              expr = true,
              buffer = true,
              desc = "Paste register",
            })
          end,
        },
      })
      require("config.grep-directory").setup()
      vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Find files" })
      vim.keymap.set("n", "<leader>fi", function()
        fzf.files({ no_ignore = true })
      end, { desc = "Find files including ignored files" })
      vim.keymap.set("n", "<leader>fm", fzf.marks, { desc = "Find Vim marks" })
      vim.keymap.set("n", "<leader>fh", fzf.helptags, { desc = "Lists available help tags" })
      vim.keymap.set("n", "<leader>fq", fzf.quickfix, { desc = "Browse quickfix" })
      vim.keymap.set("n", "<leader>fg", function()
        fzf.live_grep(grep.opts())
      end, { desc = "Live grep" })
      vim.keymap.set("v", "<leader>fg", function()
        fzf.grep_visual(grep.opts())
      end, { desc = "Grep visual selection" })
      vim.keymap.set("n", "<leader>fz", fzf.blines, { desc = "Search current buffer" })
      vim.keymap.set("n", "<leader>fe", "<cmd>FzfLua diagnostics_document<CR>", {})
      vim.keymap.set("n", "<leader>fw", "<cmd>FzfLua diagnostics_workspace<CR>", {})
      vim.keymap.set("n", "<leader>fb", "<cmd>FzfLua buffers<cr>", { desc = 'Browse buffers' })
      vim.keymap.set('n', '<leader>ft', function()
        require("config.treesitter-symbols").open()
      end, { desc = 'Treesitter symbols' })
    end
  },
  {
    "LintaoAmons/scratch.nvim",
    event = "VeryLazy",
    dependencies = {
      {"ibhagwan/fzf-lua"},
    },
    config = function()
      require("scratch").setup({ file_picker = "fzflua" })
      vim.keymap.set("n", "<leader>sr", "<cmd>Scratch<cr>")
      vim.keymap.set("n", "<leader>sor", "<cmd>ScratchOpen<cr>")
    end
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    opts = {
      latex = {
        enabled = true,
        converter = { "utftex", "latex2text" },
        inline = true,
        block = true,
      },
    },
  },
  {
    'stevearc/oil.nvim',
    opts = {
    },
    dependencies = { { "nvim-mini/mini.icons", opts = {} } },
    -- Oil must handle directory buffers during startup.
    lazy = false,
    config = function()
      require("oil").setup({
        float = {
          max_width = 0.6,
          max_height = 0.6,
        },
        columns = {
        },
      })
      vim.keymap.set("n", "-", "<CMD>Oil --float<CR>", { desc = "Open parent directory" })
      vim.keymap.set("n", "<leader>ov", '<cmd>lua require("oil").set_columns({ "icon", "permissions", "size", "mtime" })<CR>')
      vim.keymap.set("n", "<leader>onv", '<cmd>lua require("oil").set_columns {}<CR>')
    end
  },
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
      "TmuxNavigatorProcessList",
    },
    keys = {
      { "<c-h>", "<cmd>TmuxNavigateLeft<cr>", mode="n" },
      { "<c-j>", "<cmd>TmuxNavigateDown<cr>", mode="n" },
      { "<c-k>", "<cmd>TmuxNavigateUp<cr>", mode="n" },
      { "<c-l>", "<cmd>TmuxNavigateRight<cr>", mode="n" },
      { "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>", mode="n" },
    },
    init = function()
        vim.g.tmux_navigator_no_mappings = 1
    end,
  },
  {
    'stevearc/aerial.nvim',
    keys = {
      { "<leader>oo", "<cmd>AerialToggle float<CR>", desc = "[O]pen [Outline]", mode = "n" },
    },
    opts = {
      filter_kind = false,
      link_tree_to_folds = false,
      show_guides = true,
      backends = { "lsp", "treesitter", "markdown", "asciidoc", "man" },
    },

    dependencies = {
       "nvim-treesitter/nvim-treesitter",
       "nvim-tree/nvim-web-devicons"
    },
  }
}
