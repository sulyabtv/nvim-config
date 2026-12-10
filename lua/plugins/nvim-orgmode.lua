return {
  'nvim-orgmode/orgmode',
  ft = 'org',
  cmd = 'Org',
  keys = {
    {
      '<leader>oa',
      function() require('orgmode').action 'agenda.prompt' end,
      desc = 'org agenda',
    },
    {
      '<leader>oc',
      function() require('orgmode').action 'capture.prompt' end,
      desc = 'org capture',
    },
  },
  dependencies = { 'nvim-orgmode/org-bullets.nvim' },
  config = function()
    require('orgmode').setup {
      org_agenda_files = '~/syncthing/**/*',
      org_default_notes_file = '~/syncthing/uncategorized.org',

      org_startup_indented = true,
      org_startup_folded = 'content',
      org_hide_emphasis_markers = true,
      org_indent_mode_turns_on_hiding_stars = false,
      org_blank_before_new_entry = { heading = false, plain_list_item = false },
      org_cycle_separator_lines = 1,
      org_id_link_to_org_use_id = true,
      org_log_into_drawer = 'LOGBOOK',
      org_agenda_hide_empty_blocks = true,
      org_agenda_text_search_extra_files = { 'agenda-archives' },
      org_agenda_span = 'week',
      win_split_mode = function(name)
        -- span the whole screen at the bottom
        vim.cmd('botright 16split ' .. name)
        vim.w.org_window_split_mode = 'horizontal'
      end,

      org_priority_highest = 'A',
      org_priority_lowest = 'E',
      org_priority_default = 'D',

      org_todo_keywords = {
        'TODO(t)',
        'PROGRESS(p)',
        'BLOCKED(b)',
        '|',
        'DONE(d)',
        'DELEGATED(l)',
        'CANCELED(c)',
      },

      org_agenda_custom_commands = {
        w = {
          description = 'Work agenda',
          types = {
            { type = 'agenda', org_agenda_tag_filter_preset = 'work' },
          },
        },
        p = {
          description = 'Personal agenda',
          types = {
            { type = 'agenda', org_agenda_tag_filter_preset = 'personal' },
          },
        },
        c = {
          description = 'Chores agenda',
          types = {
            { type = 'agenda', org_agenda_tag_filter_preset = 'chores' },
          },
        },
        h = {
          description = 'Hobbies agenda',
          types = {
            { type = 'agenda', org_agenda_tag_filter_preset = 'hobbies' },
          },
        },
        n = {
          description = 'Notes',
          types = {
            {
              type = 'tags',
              match = '+note+DATE<="<today>"',
              org_agenda_overriding_header = 'Notes',
              -- would be nice to sort by note date or alphabetically
            },
          },
        },
        x = {
          description = 'Meetings',
          types = {
            {
              type = 'tags',
              match = '+meeting+DATE<="<today>"',
              org_agenda_overriding_header = 'Meetings',
              -- would be nice to sort by note date or alphabetically
            },
          },
        },
        T = {
          description = 'Talks',
          types = {
            {
              type = 'tags',
              match = '+talk+DATE<="<today>"|+conference',
              org_agenda_overriding_header = 'Talks',
              -- would be nice to sort by note date or alphabetically
            },
          },
        },
      },

      org_capture_templates = {
        c = {
          description = 'Generic',
          template = '* %?',
        },
      },

      mappings = {
        org = {
          org_next_visible_heading = ']]',
          org_previous_visible_heading = '[[',
          org_forward_heading_same_level = ']h',
          org_backward_heading_same_level = '[h',
          outline_up_heading = '[p',
        },
      },
    }
    -- Experimental LSP support
    vim.lsp.enable 'org'

    require('org-bullets').setup()

    -- Register new org files (that match org_agenda_files) to the agenda file list on write,
    -- so Telescope org pickers and such are aware of their existence
    vim.api.nvim_create_autocmd('BufWritePost', {
      pattern = { '*.org', '*.org_archive' },
      group = vim.api.nvim_create_augroup('org-register-new-files', { clear = true }),
      callback = function(ev)
        local files = require('orgmode').files
        local path = vim.fn.resolve(vim.fn.fnamemodify(ev.file, ':p'))
        if not files.files[path] then files:load_file(path, { persist = true }) end
      end,
    })

    -- Make verbatim visually distinct from code
    local function verbatim_highlight()
      vim.api.nvim_set_hl(0, '@org.verbatim', { link = 'Constant' })
      vim.api.nvim_set_hl(0, '@org.verbatim.delimiter', { link = 'Constant' })
    end
    verbatim_highlight() -- the colorscheme is usually set before this lazy-loaded config runs
    vim.api.nvim_create_autocmd('ColorScheme', { callback = verbatim_highlight })
  end,
}
