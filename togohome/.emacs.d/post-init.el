
;; Enabling/disabling certain modes.
(setq auto-save-default nil) ;; Disable auto saving.
(setq confirm-kill-emacs 'y-or-n-p) ;; Enable dialog confirming to close Emacs.
(setq dired-kill-when-opening-new-dired-buffer t) ;; Kill the previous visited directory Dired buffer when visiting another one.
(setq dired-movement-style 'bounded-files) ;; Keep cursor lined with files in Dired.
(setq ediff-keep-variants t) ;; Show all Diff variants in EDiff.
(electric-pair-mode 1) ;; Automatically place delimiters.
(setq make-cursor-line-fully-visible t) ;; Never let the cursor slip under the modeline.
(pixel-scroll-precision-mode 1) ;; Enable smooth scrolling.
(setq process-adaptive-read-buffering t) ;; Improve receive buffering by delaying after short reads.
(save-place-mode 1) ;; Return back to line/col of previous file.
(global-visual-line-mode 1) ;; Enable universal word wrapping.

;; Enable line and column numbers in the mode line.
(setq line-number-mode t
      column-number-mode t)

;; Enable auto-revert to update a modified file asynchronously.
(setq auto-revert-interval 3
      auto-revert-remote-files nil
      auto-revert-use-notify t
      auto-revert-avoid-polling nil)
(global-auto-revert-mode 1)

;; Configure and enable recentf for recent files.
(setq recentf-auto-cleanup (if (daemonp) 300 'never)
      recentf-max-saved-items 50)
(recentf-mode 1)
(global-set-key (kbd "C-x C-r") 'recentf-open)

;; Use the more seamless window dividers instead of window borders.
(setq window-divider-default-right-width 12
      window-divider-default-places 'right-only)
(window-divider-mode 1)

;; Configure and enable savehist for minibuffer history.
(setq history-length 300)
(savehist-mode 1)

;; Display line numbers upon opening using a programming major mode.
(add-hook 'prog-mode-hook #'display-line-numbers-mode)

;; Set fonts in Emacs (San Francisco on Mac, Geist elsewhere).
(if (eq system-type 'darwin)
    (progn
      (set-face-attribute
       'default nil :font "SFMono Nerd Font" :height 140)
      (set-face-attribute
       'variable-pitch nil :font "SF Pro" :height 140))
  (progn
    (set-face-attribute
     'default nil :font "GeistMono Nerd Font" :height 150)
    (set-face-attribute
     'variable-pitch nil :font "Geist" :height 150)))
(set-face-attribute
 'fixed-pitch nil :family 'unspecified :inherit 'default)

;; Enact the frame module for window margins and line spacing.
(use-package frame
  :ensure nil
  :config
  (setq-default
   default-frame-alist
   (append (list
            '(ns-transparent-titlebar . t)
            '(internal-border-width . 16)
            '(left-fringe           . 2)
            '(right-fringe          . 2)
            '(tool-bar-lines        . 0)
            '(line-spacing          . 2)
            '(vertical-scroll-bars  . nil))
           default-frame-alist))
  (setq-default window-resize-pixelppwise t)
  (setq-default frame-resize-pixelwise t))

;; Synchronize envvars using exec-path-from-shell.
(use-package exec-path-from-shell
  :demand t
  :commands exec-path-from-shell-initialize
  :defines exec-path-from-shell-variables
  :config
  ;; This is where the inherited envvars get referenced.
  (dolist (var '("TMPDIR"
                 "SSH_AUTH_SOCK" "SSH_AGENT_PID"
                 "GPG_AGENT_INFO"
                 "LANG" "LC_CTYPE"))
    (add-to-list 'exec-path-from-shell-variables var))
  (exec-path-from-shell-initialize))

;; Configure completion using Corfu.
(use-package corfu
  :commands global-corfu-mode
  :init
  (setq text-mode-ispell-word-completion nil) ;; Replaced by cape-dict.
  (setq read-extended-command-predicate ;; Hide mode-irrelevant entries.
        #'command-completion-default-include-p)
  (setq tab-always-indent 'complete)
  (global-corfu-mode 1))
;; (use-package corfu-terminal
;;   :after corfu
;;   :ensure (:host codeberg :repo "akib/emacs-corfu-terminal")
;;   :init (corfu-terminal-mode 1))

;; Expand completion capability using Cape.
(use-package cape
  :commands (cape-dabbrev
             cape-dict
             cape-file
             cape-elisp-block)
  :bind ("C-c p" . cape-prefix-map)
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-dict)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))

;; Enable better vertical completion with Vertico.
(use-package vertico
  :commands vertico-mode
  :init
  (setq vertico-count 10
        vertico-cycle t)
  (vertico-mode 1))

;; Make search more flexible with Orderless.
(use-package orderless
  :init
  (setq completion-styles '(orderless basic)
        completion-category-overrides '((file (styles partial-completion)))
        completion-pcm-leading-wildcard t))

;; Add descriptive annotations to completion options using Marginalia.
(use-package marginalia
  :commands marginalia-mode
  :bind (:map minibuffer-local-map
              ("M-A" . marginalia-cycle))
  :init (marginalia-mode 1))

;; TODO: Enable Embark.

;; Configure and enable the Consult searching suite.
;; TODO: Expand the present commands. Look at the minimal-emacs.d README for more info.
(use-package consult
  :commands (consult-history
             consult-man
             consult-info
             consult-fd
             consult-locate
             consult-grep
             consult-git-grep
             consult-ripgrep
             consult-line
             consult-line-multi
             consult-isearch-history)
  :functions (consult--customize-put consult-narrow-help)
  :bind (("C-c M-x" . consult-mode-command)
         ;; Basic function-related searches.
         ("C-c h" . consult-history)
         ("C-c m" . consult-man)
         ("C-c i" . consult-info)
         ;; Project/directory-wide searches.
         ("M-s d" . consult-fd)
         ("M-s c" . consult-locate)
         ("M-s g" . consult-grep)
         ("M-s G" . consult-git-grep)
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
         ;; I-search (buffer search) integration.
         ("M-s e" . consult-isearch-history)
         :map isearch-mode-map
         ("M-s e" . consult-isearch-history)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi))
  :config
  (consult-customize
   consult-ripgrep consult-git-grep consult-grep consult-man
   :preview-key '(:debounce 0.4 any))
  (setq consult-narrow-key "C-+"))

;; Enable the EAT terminal, and hook it into Eshell.
(use-package eat
  :custom (eat-term-name "xterm-256color")
  :init
  (add-hook 'eshell-load-hook #'eat-eshell-mode)
  (add-hook 'eshell-load-hook #'eat-eshell-visual-command-mode))

;; Configure diff-hl to highlight changes in buffers.
(use-package diff-hl
  :commands (diff-hl-mode
             global-diff-hl-mode)
  :hook (prog-mode . diff-hl-mode)
  :init
  (setq diff-hl-flydiff-delay 0.4
        diff-hl-show-staged-changes nil
        diff-hl-update-async t
        diff-hl-global-modes '(not pdf-view-mode image-mode
                                   archive-mode tar-mode)))

;; Configure God mode for more alpha-oriented command usage.
(use-package god-mode
  :config
  (global-set-key (kbd "C-;") 'god-local-mode))

;; Install a newer version of Transient.
(use-package transient
  :ensure (:host github :repo "magit/transient"))

;; Install Magit for utilizing Git in Emacs.
(use-package magit
  :after transient)

;; Install and bind the Casual suite.
(use-package casual
  :after transient
  :custom
  (casual-keybinding-primary "C-o")
  (casual-keybinding-secondary "M-m")
  :init
  (casual-calc-init)
  (casual-dired-init)
  (casual-ediff-init)
  (casual-help-init)
  (casual-ibuffer-init)
  (casual-image-init)
  (casual-info-init)
  ;; (casual-isearch-init) ;; TODO: Learn to use this, it can come into clutch.
  (casual-man-init))

;; Install and bind Avy and Casual Avy.
(use-package avy)
(use-package casual-avy
  :after avy transient
  :bind ("M-g" . casual-avy-tmenu))

;; TODO: Install and learn Embrace.

;; Enable aggressive indent for most major modes.
(use-package aggressive-indent
  :commands aggressive-indent-mode
  :config
  (electric-indent-mode 0)
  (global-aggressive-indent-mode 1))

;; Automatically remove whitespace using Stripspace.
(use-package stripspace
  :commands stripspace-local-mode
  :hook ((prog-mode . stripspace-local-mode)
         (text-mode . stripspace-local-mode)
         (conf-mode . stripspace-local-mode))
  :init
  (setq stripspace-only-if-initially-clean t
        stripspace-restore-column t))

;; Fix the undo system with undo-fu.
(use-package undo-fu
  :commands (undo-fu-only-undo
             undo-fu-only-redo
             undo-fu-only-redo-all
             undo-fu-disable-checkpoint)
  :init
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z") 'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") 'undo-fu-only-redo))
(use-package undo-fu-session
  :after undo-fu
  :commands (undo-fu-session-global-mode)
  :init (undo-fu-session-global-mode 1))

;; Install Vundo.
(use-package vundo)

;; Install and configure Bufferfile for modifying files open in buffers.
(use-package bufferfile
  :commands (bufferfile-copy
             bufferfile-rename
             bufferfile-delete)
  :init
  (setq bufferfile-verbose t
        bufferfile-use-vc t
        bufferfile-delete-switch-to 'parent-directory))

;; TODO: Install and configure YASnippet (would be great for LaTeX).

;; Install Modus themes, Modus Flexoki, and Doom themes (my Flexoki branch).
(use-package modus-themes)
(use-package modus-flexoki
  :after modus-themes
  :ensure (:host github :repo "dpassen/modus-flexoki"))
(use-package doom-themes
  :ensure (:host github :repo "schrobingus/doom-themes" :branch "master")
  :custom
  (doom-flexoki-opaque-vertical-bar nil)
  (doom-flexoki-light-opaque-vertical-bar nil)
  (doom-flexoki-padded-modeline t)
  (doom-flexoki-light-padded-modeline t)
  :config (load-theme 'doom-flexoki t)) ;; Non-dynamic default theme is Doom Flexoki.

;; Enact dynamic dark/light theme switching.
(use-package auto-dark
  :after doom-themes
  :custom (auto-dark-allow-osascript (eq system-type 'darwin))
  :hook
  (auto-dark-dark-mode
   . (lambda ()
       (load-theme 'doom-flexoki t)))
  (auto-dark-light-mode
   . (lambda ()
       (load-theme 'doom-flexoki-light t)))
  :init (auto-dark-mode))

;; Enable highlight-defined and highlight-quoted for Emacs Lisp.
(use-package highlight-defined
  :commands highlight-defined-mode
  :hook (emacs-lisp-mode . highlight-defined-mode))
(use-package highlight-quoted
  :commands highlight-quoted-mode
  :hook (emacs-lisp-mode . highlight-quoted-mode))

;; Change some settings about Org mode.
(use-package org
  :ensure nil
  :custom
  (org-directory "~/Notes")
  (org-startup-indented t))

;; Enable and configure Markdown mode.
(use-package markdown-mode
  :defer t
  :commands (markdown-mode
             markdown-view-mode
             gfm-mode
             gfm-view-mode)
  :mode (("\\.md\\'"       . markdown-mode)
         ("README\\.md\\'" . gfm-mode)))

;; TODO: Configure AUCTeX based on your old non-Doom config.

;; Enact latexmk with AUCTeX.
(use-package auctex-latexmk
  :custom (auctex-latexmk-inherit-TeX-PDF-mode t)
  :config (auctex-latexmk-setup))

;; Enable Web mode.
(use-package web-mode
  :defer t
  :mode
  ("\\.html?\\'" . web-mode)
  ("\\.css\\'"   . web-mode)
  ("\\.scss\\'"  . web-mode)
  ("\\.sass\\'"  . web-mode)
  ("\\.xml\\'"   . web-mode)
  ("\\.jsx?\\'"  . web-mode)
  ("\\.tsx?\\'"  . web-mode)
  ("\\.json?\\'" . web-mode)
  ("\\.php\\'"   . web-mode)
  :custom
  (web-mode-markup-indent-offset 2)
  (web-mode-css-indent-offset 2)
  (web-mode-code-indent-offset 2))

;; Enable PET mode for Python tooling detection.
(use-package pet
  :custom
  (pet-find-file-functions
   '(pet-find-file-from-project-root
     pet-locate-dominating-file))
  :init (add-hook 'python-base-mode-hook 'pet-mode -10))

;; Enable Eglot for LSP.
(use-package eglot
  :ensure nil
  :init (add-hook 'python-base-mode-hook 'eglot-ensure))

;; Enable Nix mode.
(use-package nix-mode
  :mode "\\.nix\\'")

;; Install the commander of slop machines.
(use-package agent-shell)

;; Unify folding interfaces with Kirigami.
(use-package kirigami
  :commands (kirigami-global-mode
             kirigami-open-fold
             kirigami-open-fold-rec
             kirigami-open-folds
             kirigami-close-fold
             kirigami-close-folds
             kirigami-close-folds-except-current
             kirigami-toggle-fold)
  :bind
  (("C-c z o" . kirigami-open-fold)      ;; Open fold at point.
   ("C-c z O" . kirigami-open-folds)     ;; Open all folds in the buffer.
   ("C-c z r" . kirigami-open-fold-rec)  ;; Open fold recursively.
   ("C-c z c" . kirigami-close-fold)     ;; Close fold at point.
   ("C-c z C" . kirigami-close-folds)    ;; Close all folds in the buffer.
   ("C-c z a" . kirigami-toggle-fold))   ;; Toggle fold at point.
  :init
  (kirigami-global-mode 1))

;; Enable outline-minor-mode for general section-based code folding.
;; Examples include S-expressions or Diff blocks.
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)
(add-hook 'lisp-mode-hook       #'outline-minor-mode)
(add-hook 'conf-mode-hook       #'outline-minor-mode)
(add-hook 'markdown-mode-hook   #'outline-minor-mode)
(add-hook 'diff-mode-hook       #'outline-minor-mode)
(add-hook 'nix-mode-hook        #'outline-minor-mode)

;; Enable hs-minor-mode for broadly syntax-based code folding.
;; Examples include most C-like or object oriented syntaxes. 
(add-hook 'c-mode-hook    #'hs-minor-mode)
(add-hook 'c++-mode-hook  #'hs-minor-mode)
(add-hook 'java-mode-hook #'hs-minor-mode)
(add-hook 'sh-mode-hook   #'hs-minor-mode)
(add-hook 'web-mode-hook  #'hs-minor-mode)

;; Enable outline-indent-minor-mode for indentation-based code folding.
;; Examples include Pythonic syntax or YAML blocks.
(use-package outline-indent
  :commands outline-indent-minor-mode)
(add-hook 'python-base-mode-hook #'outline-indent-minor-mode)
(add-hook 'yaml-mode-hook #'outline-indent-minor-mode)
(add-hook 'yaml-ts-mode-hook #'outline-indent-minor-mode)
;; (add-hook 'haskell-mode-hook #'outline-indent-minor-mode)

;; TODO: Figure out if treesit-fold is worth installing.

;; TODO: Install Savefold.
(use-package savefold
  :custom
  (org-startup-folded 'showeverything)
  (savefold-backends '(org outline hideshow))
  (savefold-directory (locate-user-emacs-file "savefold"))
  :config
  (with-eval-after-load 'savefold-org
    (add-to-list 'savefold-org--overlay-fold-specs 'org-fold-outline))
  (with-eval-after-load 'savefold-outline
    (advice-add 'savefold-outline--outline-foldp :around
                (lambda (orig-fn ov)
                  (or (funcall orig-fn ov)
                      (memq (overlay-get ov 'invisible) '(org-fold-outline))))))
  (savefold-mode 1))

;; TODO: Install and learn Easysession.
