if status is-interactive
    # Remove the built-in greeting; lain-effects.fish defines the NAVI layer greeting
    set -g fish_greeting

    # NAVI prompt (starship, themed per layer by lain-theme)
    if command -q starship
        starship init fish | source
    end

    # PATH
    fish_add_path ~/.local/bin

    # Editor
    set -gx EDITOR nvim
    set -gx VISUAL nvim

    # ملاحظة: كل الاختصارات والدوال بقت في:
    # ~/.config/fish/conf.d/terminal-aliases.fish
    # والقائمة الكاملة في: ~/ALIASES.md أو اكتب: aliaslist
end

# opencode
fish_add_path /home/devilman/.opencode/bin
