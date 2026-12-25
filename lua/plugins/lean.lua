-- Lean 4 support, tuned to feel close to the official VS Code Lean 4 extension.
--
-- lean.nvim drives `lake serve` / `lean --server` from the elan toolchain that
-- is active for the current project, so there is no server binary to install.
-- It provides:
--   * persistent infoview with goals, term goals, widgets, goal diffing/pins,
--     "Try this" suggestions, readable diagnostics
--   * interactive hover (`K`) with clickable subexpressions
--   * inlay hints, sign-column progress bars, unsolved-goal markers,
--     full-range diagnostic signs
--   * Unicode abbreviation expansion (`\to`, `\lambda`, ...)
--   * `:Telescope loogle` and `:Telescope lean_abbreviations`
--
-- `maplocalleader` is `,` (see `core/options.lua`), so lean.nvim's buffer-local
-- mappings never shadow the global `<Space>` maps:
--   ,i toggle infoview       ,p pause/resume pin     ,x add pin    ,c clear pins
--   ,dx diff pin             ,dc clear diff pin      ,dd auto-diff pin
--   ,dt auto-diff & clear    ,w / ,W widgets on/off  ,v view options
--   ,s accept suggestion     ,r restart file         ,\ how to type char
--   ,<Tab> jump to infoview  K interactive hover (in infoview: K/<CR> click,
--   <Tab> enter tooltip, <S-Tab> parent, gd go to def, gD declaration,
--   gy type, C or <Esc> clear)
--
-- Extra mappings added below in Lean buffers:
--   ,g goal popup      ,G term goal popup         ,e line diagnostics popup
--   ,d diagnostics loclist                          ,o Telescope Loogle
--   ,a unicode abbreviations picker                ,m / ,M imports / imported by
return {
  {
    'Julian/lean.nvim',
    event = { 'BufReadPre *.lean', 'BufNewFile *.lean' },
    init = function()
      -- Advertise snippet completion so Lean can send snippet items.
      -- Deep-merged with lean.nvim's own `lsp/leanls.lua` capabilities.
      vim.lsp.config('leanls', {
        capabilities = {
          textDocument = {
            completion = {
              completionItem = { snippetSupport = true },
            },
          },
        },
      })

      vim.g.lean_config = {
        mappings = true,
        abbreviations = { enable = true, leader = '\\' },
        infoview = {
          autoopen = true,
          orientation = 'auto',
          width = 0.36,
          height = 0.36,
          horizontal_position = 'bottom',
          indicators = 'auto',
          view_options = {
            use_widgets = true,
            show_types = true,
            show_instances = true,
            show_hidden_assumptions = true,
            show_let_values = true,
            show_term_goals = true,
          },
        },
        inlay_hint = { enabled = true },
        progress_bars = { enable = true },
        lsp = {
          enhanced_handlers = {
            hover = true,
            diagnostics = true,
          },
        },
      }
    end,
    config = function()
      -- Semantic-token highlight groups for Lean (the language server owns
      -- syntax highlighting; there is no Tree-sitter parser). `default = true`
      -- lets any colorscheme-provided `@lsp.type.*` links win.
      local hl = {
        keyword = '@keyword',
        variable = '@variable',
        property = '@property',
        namespace = '@module',
        ['function'] = '@function',
        type = '@type',
        class = '@type',
        enum = '@type',
        interface = '@type',
        struct = '@type',
        typeParameter = '@type',
        parameter = '@variable.parameter',
        enumMember = '@constant',
        event = '@variable',
        method = '@function',
        macro = '@function.macro',
        modifier = '@keyword.modifier',
        comment = '@comment',
        string = '@string',
        number = '@number',
        regexp = '@string.regexp',
        operator = '@operator',
        decorator = '@function',
        leanSorryLike = 'DiagnosticError',
      }
      for token, link in pairs(hl) do
        vim.api.nvim_set_hl(0, '@lsp.type.' .. token, { default = true, link = link })
        vim.api.nvim_set_hl(0, '@lsp.type.' .. token .. '.lean', { default = true, link = link })
      end


      -- Extra quality-of-life mappings, buffer-local to Lean files.
      local lean_maps = {
        { '<LocalLeader>g', '<cmd>LeanGoal<cr>', 'Lean: goal popup' },
        { '<LocalLeader>G', '<cmd>LeanTermGoal<cr>', 'Lean: term goal popup' },
        { '<LocalLeader>e', '<cmd>LeanLineDiagnostics<cr>', 'Lean: line diagnostics popup' },
        { '<LocalLeader>d', vim.diagnostic.setloclist, 'Lean: diagnostics to loclist' },
        { '<LocalLeader>o', '<cmd>Telescope loogle<cr>', 'Lean: Loogle search' },
        { '<LocalLeader>a', '<cmd>Telescope lean_abbreviations<cr>', 'Lean: unicode abbreviations' },
        { '<LocalLeader>m', '<cmd>LeanModuleImports<cr>', 'Lean: module imports' },
        { '<LocalLeader>M', '<cmd>LeanModuleImportedBy<cr>', 'Lean: module imported by' },
      }
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'lean',
        callback = function(args)
          for _, m in ipairs(lean_maps) do
            vim.keymap.set('n', m[1], m[2], { buffer = args.buf, desc = m[3] })
          end
        end,
      })
    end,
  },
  {
    'kosayoda/nvim-lightbulb',
    event = 'LspAttach',
    opts = { autocmd = { enabled = true } },
  },
}
