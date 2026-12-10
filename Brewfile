# External programs this Neovim config uses (macOS).
# Install everything with:  brew bundle --file=~/.config/nvim/Brewfile
#
# Not from Homebrew:
#   - make, git, curl, unzip, python3: Xcode command line tools (xcode-select --install)
#   - rust-analyzer: rustup component add rust-analyzer
#   - latexmk, chktex: sudo tlmgr install latexmk chktex (after basictex)
#   - LSP servers, formatters, linters: installed by mason on first start (needs node)

# Neovim itself, nightly: bob use nightly
brew "bob"

# Core
cask "font-meslo-lg-nerd-font"  # icons (vim.g.have_nerd_font)
brew "ripgrep"          # telescope grep
brew "fd"               # telescope file search
brew "tree-sitter-cli"  # nvim-treesitter compiles parsers with it
brew "node"             # mason's npm-based tools (prettier, markdownlint, bash-language-server)
brew "lazygit"          # <leader>gg
brew "tmux"

# Images in documents (snacks.image, img-clip)
cask "ghostty"          # terminal with the kitty graphics protocol
brew "imagemagick"      # converts non-PNG images for display
brew "ghostscript"      # lets imagemagick render PDF pages
brew "pngpaste"         # img-clip reads clipboard images with it

# LaTeX (vimtex, linting, :TexReflow)
cask "basictex"         # pdflatex; also renders LaTeX math previews in org and markdown
cask "skim"             # vimtex PDF viewer with forward and inverse search
brew "latexindent"      # :TexReflow and <leader>lf

# Optional
brew "pandoc"           # zotcite: export documents with resolved citations
