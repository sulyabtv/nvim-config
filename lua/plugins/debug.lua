local function dap(fn, ...)
  local args = { ... }
  return function() require('dap')[fn](unpack(args)) end
end

return {
  'mfussenegger/nvim-dap',
  dependencies = {
    { 'igorlfs/nvim-dap-view', version = '1.*' },
    'mason-org/mason.nvim',
    'jay-babu/mason-nvim-dap.nvim',
  },
  keys = {
    { '<leader>db', dap 'toggle_breakpoint', desc = 'Toggle breakpoint' },
    { '<leader>dB', function() require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, desc = 'Conditional breakpoint' },
    { '<leader>dc', dap 'continue', desc = 'Start / continue' },
    { '<leader>di', dap 'step_into', desc = 'Step into' },
    { '<leader>do', dap 'step_over', desc = 'Step over' },
    { '<leader>dO', dap 'step_out', desc = 'Step out' },
    { '<leader>dl', dap 'run_last', desc = 'Run last' },
    { '<leader>dr', dap 'restart', desc = 'Restart' },
    { '<leader>dt', dap 'terminate', desc = 'Terminate' },
    { '<leader>dv', '<Cmd>DapViewToggle<CR>', desc = 'Toggle debug view' },
    { '<leader>dw', '<Cmd>DapViewWatch<CR>', mode = { 'n', 'x' }, desc = 'Watch expression' },
    { '<F5>', dap 'continue', desc = 'Debug: start / continue' },
    { '<F1>', dap 'step_into', desc = 'Debug: step into' },
    { '<F2>', dap 'step_over', desc = 'Debug: step over' },
    { '<F3>', dap 'step_out', desc = 'Debug: step out' },
  },
  config = function()
    require('dap-view').setup {
      auto_toggle = true, -- open when a session starts, close when it ends
      winbar = {
        sections = {
          'console',
          'watches',
          'scopes',
          'exceptions',
          'breakpoints',
          'threads',
          'repl',
        },
        controls = { enabled = true },
      },
      virtual_text = { enabled = true }, -- variable values inline
    }

    -- Signs and fallback highlights
    for name, sign in pairs {
      DapBreakpoint = { text = '●', hl = 'DiagnosticError' },
      DapBreakpointCondition = { text = '◆', hl = 'DiagnosticWarn' },
      DapBreakpointRejected = { text = '○', hl = 'Comment' },
      DapLogPoint = { text = '◆', hl = 'DiagnosticInfo' },
      DapStopped = { text = '▶', hl = 'DiagnosticOk', linehl = 'debugPC' },
    } do
      vim.api.nvim_set_hl(0, name, { default = true, link = sign.hl })
      vim.fn.sign_define(name, { text = sign.text, texthl = name, linehl = sign.linehl })
    end

    require('mason-nvim-dap').setup {
      ensure_installed = { 'python', 'codelldb' }, -- codelldb for rust/c/c++
      handlers = {}, -- default adapter and launch config for each
    }
  end,
}
