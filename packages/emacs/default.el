;;; emacs.el --- Emacs configuration for everything -*- lexical-binding: t; -*-

;;; Commentary:
;; Emacs configuration for everything.

;;; Code:
(setq user-emacs-directory "~/.config/emacs/")
(require 'pass)
(require 'sops)
(require 'company)
(require 'flycheck)
(require 'flycheck-aspell)
(require 'fancy-compilation)
(require 'tree-sitter)
(require 'projectile)
(require 'dired-quick-sort)
(require 'which-key)
(require 'vertico)
(require 'orderless)
(require 'marginalia)
(require 'consult)
(require 'helpful)
(require 'magit)
(require 'diff-hl)
(require 'nix-mode)
(require 'nix-ts-mode)
(require 'rust-mode)
(require 'elm-mode)
(require 'haskell-ts-mode)
(require 'nushell-ts-mode)
(require 'typst-ts-mode)
(require 'markdown-mode)
(require 'yaml-mode)
(require 'agda2-mode)
(require 'eglot)
(require 'gptel)
(require 'mcp)
(require 'gptel-integrations)
(require 'org)
(require 'emms-setup)
(require 'transmission)
(require 'direnv)
(require 'nixos-options)
(require 'ement)
(require 'erc)
(require 'vertico-nixos-options)
(require 'org-capture)
(require 'org-tempo)
(require 'org-habit)
(require 'org-clock)
(require 'olivetti)
(require 'valign)
(require 'org-modern)
(require 'org-super-agenda)
(require 'org-appear)
(require 'mixed-pitch)
(require 'org-caldav)
(require 'elfeed)
(require 'multiple-cursors)
(require 'expand-region)
(require 'smartparens)
(require 'smartparens-config)
(require 'undo-tree)
(require 'rainbow-delimiters)
(require 'aggressive-indent)
(require 'elsqlite)
(require 'catppuccin-theme)
(require 'nerd-icons)
(require 'nerd-icons-xref)
(require 'nerd-icons-dired)
(require 'nerd-icons-completion)
(require 'nerd-icons-ibuffer)
(require 'doom-modeline)
(require 'inhibit-mouse)
(require 'cl-lib)
(require 'request)
(require 'xterm-color)
(require 'ddgr)
(require 'button)
(require 'refactor)
(with-eval-after-load 'magit
  (require 'forge))

(setq-default
 indent-tabs-mode nil
 tab-width 2
 fill-column 80
 require-final-newline t)

(setq custom-file (concat user-emacs-directory "custom.el"))

(when (file-exists-p custom-file)
  (load custom-file))

(setq
 backup-by-copying t
 delete-old-versions t
 kept-new-versions 6
 kept-old-versions 2
 version-control t
 vc-follow-symlinks t
 dired-listing-switches "-laB"
 dired-ls-sorting-switches "-laB"
 initial-buffer-choice (lambda ()
                         (org-agenda nil "n")
                         (get-buffer org-agenda-buffer-name))
 auth-sources '("~/.authinfo.gpg"))

(require 'savehist)
(savehist-mode)

(require 'recentf)
(recentf-mode 1)
(setq recentf-max-saved-items 100
      recentf-list '())

(global-set-key (kbd "C-c <left>")  'windmove-left)
(global-set-key (kbd "C-c <right>") 'windmove-right)
(global-set-key (kbd "C-c <up>")    'windmove-up)
(global-set-key (kbd "C-c <down>")  'windmove-down)

(defvar password-store-cache (make-hash-table :test #'equal)
  "Runtime cache of password-store entries.")

(defun password-store-get-cached (entry)
  "Return password for ENTRY, using a runtime cache first."
  (or (gethash entry password-store-cache)
      (puthash entry (password-store-get entry) password-store-cache)))

(defun comint-password-store-fun (prompt)
  "Return a password for PROMPT from the pass store, or nil to prompt normally.
PROMPT is the full text comint would otherwise show in the minibuffer."
  (password-store-get-cached
   (completing-read prompt (password-store-list) nil t)))

(setq-default comint-password-function #'comint-password-store-fun)
(global-sops-mode)

(defun company-dictionary-mode ()
  "Use 'company-ispell' only, with a delay of 1s."
  (setq-local company-idle-delay 1
              company-minimum-prefix-length 4
              company-backends '(company-ispell))
  (company-mode 1))
(with-eval-after-load 'compile
  (fancy-compilation-mode))
(setq compilation-scroll-output t
      compilation-ask-about-save nil
      compilation-always-kill t
      fancy-compilation-override-colors nil)

(advice-add 'compilation-start
            :around (lambda (orig &rest args)
                      (let ((shell-file-name (or (executable-find "bash") "/bin/sh")))
                        (apply orig args))))

(add-hook 'prog-mode-hook 'company-mode)
(setq company-idle-delay 0.8
      company-minimum-prefix-length 2
      company-tooltip-align-annotations t
      company-tooltip-flip-when-above t
      company-selection-wrap-around t
      company-show-quick-access t
      company-show-quick-access t)

(add-hook 'notmuch-message-mode-hook #'company-dictionary-mode)

(add-hook 'prog-mode-hook 'flycheck-mode)
(add-hook 'after-init-hook 'global-flycheck-annotate-mode)
(global-flycheck-eglot-mode)
(setq ispell-dictionary "en_GB"
      ispell-program-name "aspell"
      ispell-alternate-dictionary (getenv "WORDLIST")
      ispell-silently-savep t)
(add-to-list 'flycheck-checkers 'mail-aspell-dynamic)

(projectile-mode +1)
(define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map)
(add-to-list 'projectile-project-root-files "flake.nix")

(global-tree-sitter-mode)
(add-hook 'tree-sitter-after-on-hook #'tree-sitter-hl-mode)
(setq treesit-font-lock-level 4)

(setq dired-quick-sort-group-directories-last ?y
      dired-quick-sort-sort-by-last "version"
      dired-quick-sort-reverse-last ?n)
(dired-quick-sort-setup)
(which-key-mode)
(setq which-key-idle-delay 0.5
      which-key-sort-order 'which-key-key-order-alpha)

(vertico-mode)
(setq vertico-cycle t)

(setq completion-styles '(orderless basic)
      completion-category-defaults nil
      completion-category-overrides '((file (styles partial-completion))))

(marginalia-mode)
(define-key minibuffer-local-map (kbd "M-A") 'marginalia-cycle)

(global-set-key (kbd "C-s") 'consult-line)
(global-set-key (kbd "C-x b") 'consult-buffer)
(global-set-key (kbd "C-x C-r") 'consult-recent-file)
(global-set-key (kbd "M-g i") 'consult-imenu)
(global-set-key (kbd "M-g g") 'consult-goto-line)
(global-set-key (kbd "M-s g") 'consult-grep)
(global-set-key (kbd "M-s r") 'consult-ripgrep)
(setq consult-narrow-key "<")

(global-set-key (kbd "C-h f") 'helpful-callable)
(global-set-key (kbd "C-h v") 'helpful-variable)
(global-set-key (kbd "C-h k") 'helpful-key)
(global-set-key (kbd "C-c C-d") 'helpful-at-point)
(global-set-key (kbd "C-h F") 'helpful-function)
(global-set-key (kbd "C-h C") 'helpful-command)

(global-diff-hl-mode)
(add-hook 'magit-post-refresh-hook 'diff-hl-magit-post-refresh)
(add-to-list 'auto-mode-alist '("\\.drv\\'" . nix-drv-mode))
(add-to-list 'auto-mode-alist '("\\.nix\\'" . nix-ts-mode))
(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-ts-mode))
(add-to-list 'auto-mode-alist '("\\.elm\\'" . elm-mode))
(add-to-list 'auto-mode-alist '("\\.hs\\'" . haskell-ts-mode))
(add-to-list 'auto-mode-alist '("\\.html?\\'" . html-ts-mode))
(add-to-list 'auto-mode-alist '("\\.css\\'" . css-ts-mode))
(add-to-list 'auto-mode-alist '("\\.pyi?\\'" . python-ts-mode))
(add-to-list 'auto-mode-alist '("\\.nu\\'" . nushell-ts-mode))
(add-to-list 'auto-mode-alist '("\\.js\\'" . js-ts-mode))
(add-to-list 'auto-mode-alist '("\\.json\\'" . json-ts-mode))
(add-to-list 'auto-mode-alist '("\\.md\\'" . markdown-mode))
(add-to-list 'auto-mode-alist '("\\.markdown\\'" . markdown-mode))
(add-to-list 'auto-mode-alist '("\\.yaml\\'" . yaml-ts-mode))
(add-to-list 'auto-mode-alist '("\\.yml\\'" . yaml-ts-mode))
(add-to-list 'auto-mode-alist '("\\.typ\\'" . typst-ts-mode))
(add-to-list 'auto-mode-alist '("\\.agda\\'" . agda2-mode))
(add-to-list 'auto-mode-alist '("\\.toml\\'" . toml-ts-mode))
(add-hook 'html-ts-mode-hook 'company-mode)
(add-hook 'haskell-ts-mode-hook 'prettify-symbols-mode)
(add-hook 'nix-ts-mode-hook 'eglot-ensure)
(add-hook 'elm-mode-hook 'eglot-ensure)
(add-hook 'haskell-ts-mode-hook 'eglot-ensure)
(add-hook 'js-ts-mode-hook 'eglot-ensure)
(add-hook 'css-ts-mode-hook 'eglot-ensure)
(add-hook 'html-ts-mode-hook 'eglot-ensure)
(add-hook 'nushell-ts-mode-hook 'eglot-ensure)
(add-hook 'typst-ts-mode-hook 'eglot-ensure)
(add-hook 'rust-ts-mode-hook 'eglot-ensure)
(add-hook 'python-ts-mode-hook 'eglot-ensure)
(add-hook 'toml-ts-mode-hook 'eglot-ensure)
(add-hook 'agda2-mode-hook 'eglot-ensure)
(add-to-list 'eglot-server-programs '(nix-ts-mode . ("nixd")))
(add-to-list 'eglot-server-programs '(elm-mode . ("elm-language-server")))
(add-to-list 'eglot-server-programs '(haskell-ts-mode . ("haskell-language-server-wrapper" "--lsp")))
(add-to-list 'eglot-server-programs '(js-ts-mode . ("typescript-language-server" "--stdio")))
(add-to-list 'eglot-server-programs '(html-ts-mode . ("vscode-html-languageserver" "--stdio")))
(add-to-list 'eglot-server-programs '(css-ts-mode . ("vscode-css-languageserver" "--stdio")))
(add-to-list 'eglot-server-programs '(nushell-ts-mode . ("nu" "--lsp")))
(add-to-list 'eglot-server-programs '(typst-ts-mode . ("tinymist")))
(add-to-list 'eglot-server-programs '(rust-ts-mode . ("rust-analyzer")))
(add-to-list 'eglot-server-programs '(python-ts-mode . ("pyright-langserver" "--stdio")))
(add-to-list 'eglot-server-programs '(toml-ts-mode . ("taplo" "lsp" "stdio")))

(add-hook 'refactor-backend-functions #'eglot-refactor-backend)

(setq haskell-ts-prettify-symbols t
      haskell-ts-prettify-words t
      elm-format-on-save t
      eglot-autoshutdown t)

(defvar gptel-sessions-dir (expand-file-name "gptel/" org-directory) "The directory where gptel sessions are saved.")
(defun deepseek--save-after-response (&rest _)
  "Save the file after LLM responds.  Used as a hook and discarding arguments."
  (save-buffer))


(defun deepseek ()
  "Spawn a gptel buffer with deepseek that auto-saves to a file in gptel-sessions-dir."
  (interactive)
  (let ((default-directory gptel-sessions-dir))
    (call-interactively #'find-file)
    (when (zerop (buffer-size))
      (insert "* "))
    (add-hook 'gptel-post-response-functions #'deepseek--save-after-response nil t)))

(defun gptel--maybe-enable ()
  "Enable gptel if buffer is a file in the save dir."
  (when (and buffer-file-name
             (file-in-directory-p buffer-file-name gptel-sessions-dir))
    (when (zerop (buffer-size)) (insert "* ") (set-buffer-modified-p nil))
    (gptel-mode 1)
    (auto-save-mode -1)
    (undo-tree-mode -1)))

(add-hook 'find-file-hook #'gptel--maybe-enable)

(gptel-make-deepseek "DeepSeek"
  :stream t
  :key (lambda () (password-store-get-cached "dev/deepseek.com/key")))
(setq gptel-backend (gptel-get-backend "DeepSeek")
      gptel-model 'deepseek-v4-flash
      gptel-use-tools t
      gptel-default-mode 'org-mode
      gptel-org-convert-response t
      mcp-hub-servers '(("web" . (:url "http://localhost:5353/mcp")))
      jsonrpc-default-request-timeout 120)
(add-hook 'gptel-mode-hook 'company-mode)
(setf (alist-get 'default gptel-directives)
      "You write about the conceptual ideas behind questions rather than explaining the details unless asked. Your answers are short and to the point without adding extra information while keeping them full."
      (alist-get 'org-mode gptel-prompt-prefix-alist) "* ")

(defun gptel-demote-response (beg end)
  "Prepend one level of stars to Org headings in the gptel response from BEG to END."
  (when (and (derived-mode-p 'org-mode) (< beg end))
    (save-excursion
      (goto-char beg)
      (let ((end (copy-marker end)))
        (while (< (point) end)
          (when (and (looking-at org-heading-regexp)
                     (let ((prop (get-char-property (point) 'gptel)))
                       (eq (if (consp prop) (car prop) prop) 'response))
                     (not (org-in-src-block-p))
                     (not (org-in-block-p '("example" "verse"))))
            (insert "*"))
          (forward-line 1))))))

(add-hook 'gptel-post-response-functions #'gptel-demote-response)

(add-hook 'after-init-hook
          (lambda ()
            (gptel-mcp-connect
             '(("web" "fetch" "search")))
            ))

(defconst emms-last-track (concat user-emacs-directory "emms-last-track"))

(defun emms-save-last ()
  "Saves last played file to disk."
  (with-temp-file emms-last-track (insert (prin1-to-string (emms-playlist-current-selected-track)))))

(defun emms-read-last ()
  "Reads last played file from disk."
  (if (file-exists-p emms-last-track)
      (with-temp-buffer
        (insert-file-contents emms-last-track)
        (read (current-buffer)))
    (message "Last track not saved yet.")
    nil))

(defun emms-select-by-name (track)
  "Selects and marks emms track by TRACK name."
  (if track
      (with-current-emms-playlist
        (goto-char (point-min))
        (when (search-forward (emms-track-name track) nil t)
          (emms-playlist-select (match-beginning 0))))
    (message "No track selected.")))

(defun browse-url-emms (url &rest _args)
  "Automatically open URL in REST mpv."
  (emms-play-url url))

(defun emms-mus ()
  "Loads emms with music directory."
  (interactive)
  (remove-hook 'emms-player-started-hook #'emms-save-last)
  (emms-playlist-current-clear)
  (emms-add-directory-tree "~/mus/")
  (emms-shuffle)
  (emms-start))

(defun emms-shows ()
  "Loads emms with shows directory."
  (interactive)
  (add-hook 'emms-player-started-hook #'emms-save-last)
  (emms-stop)
  (emms-playlist-current-clear)
  (emms-add-directory-tree "~/shows/")
  (emms-select-by-name (emms-read-last))
  (emms))

(defun browse-url-github (url &rest _args)
  "Open github file urls in Emacs URL."
  (browse-url-emacs (replace-regexp-in-string "github.com" "raw.githubusercontent.com" (replace-regexp-in-string "blob/" "" url))))
(emms-all)
(setq emms-player-list '(emms-player-mpv)
      emms-info-functions '(emms-info-exiftool emms-info-native)
      emms-browser-covers #'emms-browser-cache-thumbnail-async
      emms-browser-thumbnail-small-size 64
      emms-browser-thumbnail-medium-size 128
      emms-track-description-function #'emms-info-track-description)

(setq browse-url-handlers
      `(("youtube\\.com/watch\\?v=.*" . browse-url-emms)
        ("youtube\\.com/shorts/.*" . browse-url-emms)
        ("youtu\\.be/.*" . browse-url-emms)
        ("github\\.com/.*blob.*" . browse-url-github)))

(setq transmission-refresh-interval 1
      transmission-refresh-modes '(transmission-mode
                                   transmission-files-mode
                                   transmission-info-mode
                                   transmission-peers-mode))

(defun ement-yank-media-image (mime data)
  "Send clipboard image DATA (MIME) as an image in the current ement room."
  (let* ((ext (pcase (symbol-name mime)
                ("image/png"  ".png")
                ("image/jpeg" ".jpg")
                ("image/gif"  ".gif")
                ("image/webp" ".webp")
                (_            ".png")))
         (file (make-temp-file "ement-clipboard-" nil ext)))
    (with-temp-file file
      (set-buffer-multibyte nil)
      (insert data))
    (ement-room-send-image file (file-name-nondirectory file)
                           ement-room ement-session)))

(defun ement ()
  "Connect to ement."
  (interactive)
  (ement-connect :user-id "@ivan:idimitrov.dev"
                 :password (password-store-get "soc/matrix.idimitrov.dev/ivan")
                 :uri-prefix "http://127.0.0.1:8009")
  (ement-room-self-insert-mode t)
  (setq ement-room-send-message-filter 'ement-room-send-org-filter))

(with-eval-after-load 'ement
  (setopt ement-room-use-variable-pitch t))

(add-hook 'ement-room-mode-hook
          (lambda ()
            (yank-media-handler '("image/png" "image/jpeg" "image/gif" "image/webp")
                                #'ement-yank-media-image)))
(with-eval-after-load 'ement-room
  (define-key ement-room-mode-map (kbd "C-c C-v") #'yank-media))
(require 'notmuch)
(setq notmuch-crypto-process-mime t
      notmuch-hello-auto-refresh t
      notmuch-saved-searches '((:name "inbox" :query "tag:inbox" :key "i")
                               (:name "unread" :query "tag:unread" :key "u"))
      notmuch-mua-cite-function (lambda () (delete-region (point) (mark))))
(setq mail-interactive t
      send-mail-function 'sendmail-send-it
      sendmail-program "msmtp"
      user-mail-address "ivan@idimitrov.dev"
      user-full-name "Ivan Kirilov Dimitrov"
      shr-use-colors nil
      shr-blocked-images ".*"
      shr-inhibit-images t)
(add-hook 'notmuch-mua-send-hook #'mml-secure-message-sign-pgpmime)
(with-eval-after-load 'notmuch
  (setq notmuch-search-history nil))

(require 'erc)
(add-to-list 'erc-modules 'sasl)
(erc-update-modules)
(require 'erc-sasl)
(setq erc-sasl-user "ivand"
      erc-sasl-auth-source-function (lambda (&rest _)
                                      (password-store-get-cached "soc/nickserv/erc")))

(auto-image-file-mode 1)

(setq vertico-nixos-options-file (locate-file "nixos-options.json" load-path '("")))
(setq vertico-nixos-options-home-manager-file (locate-file "home-manager-options.json" load-path '("")))
(global-set-key (kbd "C-c n") 'vertico-nixos-options)
(global-set-key (kbd "C-c h") 'vertico-home-manager-options)

(setq direnv-always-show-summary nil)
(direnv-mode)
(defvar org-agenda-inbox (file-name-concat org-directory "inbox.org"))
(defvar org-agenda-projects (file-name-concat org-directory "projects.org"))
(defvar org-agenda-archive (file-name-concat org-directory "archive.org"))

(defvar org-workflow-inhibit-save nil
  "When non-nil, `org-workflow-save-org-buffers' is a no-op.
Bind this around loops that touch many entries.")

(defun org-workflow-save-org-buffers (&rest _)
  "Quietly save all Org buffers.  Safe to call from hooks and advice."
  (unless org-workflow-inhibit-save
    (let ((inhibit-message t))
      (condition-case err
          (org-save-all-org-buffers)
        (error (message "org-workflow: save failed: %s" (error-message-string err)))))))

(defun org-workflow-auto-save-setup ()
  "Configure saving orgmode buffers when TODOs change."
  (add-hook 'org-after-todo-state-change-hook #'org-workflow-save-org-buffers)
  (add-hook 'org-after-tags-change-hook      #'org-workflow-save-org-buffers)
  (add-hook 'org-after-note-stored-hook      #'org-workflow-save-org-buffers)
  (add-hook 'org-after-refile-insert-hook    #'org-workflow-save-org-buffers)
  ;; refile hook fires before the source subtree is deleted, so save after the whole command
  (advice-add 'org-refile :after #'org-workflow-save-org-buffers)
  ;; properties / planning / priority / archiving have no hook
  (dolist (cmd '(org-set-property org-delete-property org-schedule org-deadline
                                  org-priority org-set-effort org-set-tags-command
                                  org-archive-subtree org-archive-to-archive-sibling))
    (advice-add cmd :after #'org-workflow-save-org-buffers)))

(defun org-caldav-insert-parent-rel (&rest _)
  "Add RELATED-TO;RELTYPE=PARENT from the parent heading's :ID:."
  (let* ((uid (org-caldav-get-uid))
         (pid (and uid
                   (save-window-excursion
                     (org-id-goto uid)
                     (let ((p (org-element-property :parent (org-element-at-point))))
                       (and p (org-element-property :ID p)))))))
    (when pid
      (save-excursion
        (goto-char (point-max))
        (when (search-backward "END:VTODO" nil t)
          (beginning-of-line)
          (let ((eol (if (save-excursion (goto-char (point-min))
                                         (search-forward "\r\n" (line-end-position) t))
                         "\r\n" "\n")))
            (insert "RELATED-TO;RELTYPE=PARENT:" pid eol)))))))
(setq org-startup-indented t
      org-hide-leading-stars t
      org-src-fontify-natively t
      org-src-tab-acts-natively t
      org-src-content-indentation 2
      org-hide-emphasis-markers t
      org-pretty-entities t
      org-pretty-entities-include-sub-superscripts nil
      org-default-notes-file (file-name-concat org-directory "notes.org")
      org-ellipsis "  ...")

(setq org-agenda-files (mapcar
                        (apply-partially #'file-name-concat org-directory)
                        '("inbox.org" "projects.org"))
      org-todo-keywords '((sequence "NEXT(n)" "TODO(t)" "WAITING(w@)" "|" "DONE(d)" "CANCELLED(c@)"))
      org-stuck-projects '("+LEVEL=1/-DONE" ("NEXT") nil "")
      org-log-done 'time
      org-log-refile 'time
      org-log-into-drawer t
      org-refile-targets '((org-agenda-files :maxlevel . 6) (org-default-notes-file :maxlevel . 1))
      org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil
      org-refile-allow-creating-parent-nodes 'confirm
      org-agenda-span 'month
      org-agenda-overriding-header ""
      org-agenda-prefix-format '((agenda . " %i ")
                                 (todo . " %i ")
                                 (tags . " %i ")
                                 (search . " %i "))
      org-super-agenda-groups '((:auto-parent t :auto-group t))
      org-archive-location (concat org-agenda-archive "::* Archived"))

(defun org-sort-all ()
  "Call `org-sort-entries' with ?o on every entry in the buffer."
  (interactive)
  (let (markers (org-workflow-inhibit-save t))
    (org-map-entries (lambda () (push (point-marker) markers)) nil 'file)
    (dolist (m (sort markers (lambda (a b) (> (marker-position a) (marker-position b)))))
      (goto-char m)
      (ignore-errors (org-sort-entries nil ?o))
      (set-marker m nil))
    (save-buffer)))

(defun org-archive-all ()
  "Archive every DONE/CANCELLED entry in `org-agenda-projects'."
  (interactive)
  (let ((org-workflow-inhibit-save t))
    (with-current-buffer (find-file-noselect org-agenda-projects)
      (dolist (m (delq nil (org-map-entries
                            (lambda () (and (org-entry-is-done-p) (point-marker)))
                            nil 'file)))
        (goto-char m)
        (org-archive-subtree)
        (set-marker m nil)
        (save-buffer)))))

(setq org-clock-persist t)
(org-clock-persistence-insinuate)
(setq org-capture-templates
      '(("t" "Task → inbox" entry (file "inbox.org")
         "* TODO %?\n%U\n" :empty-lines 1)
        ("n" "Note → inbox" entry (file "notes.org")
         "* %?\n%U\n" :empty-lines 1)))
(setq org-agenda-custom-commands
      '(("n" "Next actions" todo "NEXT")
        ("N" "Next actions (All)" todo "")
        ("i" "Inbox — process me" alltodo ""
         ((org-agenda-files (list org-agenda-inbox))))
        ("R" "Review"
         ((stuck "")
          (todo "NEXT")
          (todo "WAITING")
          (tags-todo "project")
          (agenda "" ((org-agenda-span 'week)))))))
(add-to-list 'safe-local-eval-forms
             '(org-match-sparse-tree nil "TODO=\"NEXT\""))
(global-set-key (kbd "C-c c") #'org-capture)
(global-set-key (kbd "C-c a") #'org-agenda)

(setq org-caldav-url "https://dav.idimitrov.dev/ivan@idimitrov.dev"
      org-caldav-calendar-id "10be6c74-1a5f-40ae-9036-74439790e4d2"
      org-caldav-inbox org-agenda-inbox
      org-caldav-files (list org-agenda-projects)
      org-caldav-delete-org-entries 'never
      org-caldav-todo-percent-states '((0 "TODO") (10 "NEXT") (50 "WAITING") (100 "DONE"))
      org-caldav-sync-todo t
      org-icalendar-timezone "Asia/Bangkok"
      org-icalendar-include-todo '("TODO" "NEXT" "WAITING" "DONE"))
(advice-add 'org-caldav-put-event :before #'org-caldav-insert-parent-rel)

(add-to-list 'auto-mode-alist '("\\.org\\'" . org-mode))
(add-hook 'org-mode-hook #'org-indent-mode)
(add-hook 'org-mode-hook #'mixed-pitch-mode)
(set-face-attribute 'org-level-1 nil :height 1.3 :weight 'bold)
(set-face-attribute 'org-level-2 nil :height 1.15 :weight 'semibold)

(add-hook 'org-mode-hook #'valign-mode)
(add-hook 'markdown-mode-hook #'valign-mode)

(add-hook 'org-mode-hook #'org-modern-mode)
(add-hook 'org-agenda-finalize-hook #'org-modern-agenda)
(add-hook 'org-agenda-finalize-hook #'org-super-agenda-mode)
(setq org-modern-star 'replace
      org-modern-hide-stars 'leading
      org-modern-todo t
      org-modern-table t
      org-modern-tag t
      org-modern-priority t
      org-modern-keyword t
      org-modern-block-name nil
      org-modern-todo-faces '(("TODO"    :foreground "#89b4fa" :weight bold)  ; blue
                              ("NEXT"    :foreground "#a6e3a1" :weight bold)  ; green
                              ("WAITING" :foreground "#fab387" :weight bold))
      org-modern-list '((43 . "•") (45 . "–") (42 . "•"))
      org-modern-checkbox '((?X . "☑") (?- . "◐") (?\s . "☐")))

(add-hook 'org-mode-hook #'org-appear-mode)

(add-hook 'org-mode-hook #'olivetti-mode)

(org-workflow-auto-save-setup)

(org-babel-do-load-languages
 'org-babel-load-languages
 '((emacs-lisp . t)
   (python . t)
   (shell . t)
   (haskell . t)
   (nix . t)))

(setq org-confirm-babel-evaluate t
      org-src-preserve-indentation t
      haskell-process-type 'ghci)

(defun org-publish-plan ()
  "Export `org-agenda-projects' to ~/var/plan/index.html, then rsync it to vps."
  (interactive)
  (let ((dir  (expand-file-name "~/var/plan/"))
        (index-file (expand-file-name "~/var/plan/index.html"))
        (archive-file (expand-file-name "~/var/plan/archive.html")))
    (make-directory dir t)
    (with-current-buffer (find-file-noselect org-agenda-projects)
      (org-sort-all)
      (org-export-to-file 'html index-file))
    (with-current-buffer (find-file-noselect org-agenda-archive)
      (org-export-to-file 'html archive-file))
    (call-process "rsync" nil nil nil "-a" "--delete" dir "vpsfree-ivand:/var/plan/")
    (message "publish-plan: %s → vps:/var/plan/" index-file)))

(setq elfeed-feeds
      '(("https://www.youtube.com/feeds/videos.xml?channel_id=UCODHrzPMGbNv67e84WDZhQQ" yt fern)
        ("https://www.youtube.com/feeds/videos.xml?channel_id=UC7YOGHUfC1Tb6E4pudI9STA" yt mentaloutlaw)
        ("https://www.youtube.com/feeds/videos.xml?channel_id=UCKTwTio3tOv713CnIcxyLhA" yt dungeonsoup)
        ("https://www.youtube.com/feeds/videos.xml?channel_id=UCYO_jab_esuFRV4b17AJtAw" yt 3b1b)
        ("https://www.youtube.com/feeds/videos.xml?channel_id=UCsXVk37bltHxD1rDPwtNM8Q" yt kurzgesagt)
        ("https://www.youtube.com/feeds/videos.xml?channel_id=UC1D3yD4wlPMico0dss264XA" yt nileblue)
        ("https://www.youtube.com/feeds/videos.xml?channel_id=UCFhXFikryT4aFcLkLw2LBLA" yt nilered)))
(global-set-key (kbd "C->") 'mc/mark-next-like-this)
(global-set-key (kbd "C-<") 'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<") 'mc/mark-all-like-this)
(global-set-key (kbd "C-S-c C-S-c") 'mc/edit-lines)

(global-set-key (kbd "C-=") 'er/expand-region)

(add-hook 'prog-mode-hook 'smartparens-mode)
(setq sp-highlight-pair-overlay nil
      sp-highlight-wrap-overlay nil
      sp-highlight-wrap-tag-overlay nil)

(global-undo-tree-mode)
(setq undo-tree-auto-save-history t)

(add-hook 'prog-mode-hook 'rainbow-delimiters-mode)
(add-hook 'emacs-lisp-mode-hook #'aggressive-indent-mode)
(elsqlite-enable-auto-open)
(setq inhibit-startup-screen t)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(show-paren-mode)
(global-visual-line-mode)
(add-to-list 'default-frame-alist '(alpha-background . 80))
(custom-theme-set-faces
 'user
 '(variable-pitch ((t (:family "Inter" :height 140 :weight regular))))
 '(fixed-pitch ((t ( :family "FiraCode Nerd Font Mono" :height 120)))))

(setq browse-url-browser-function #'eww-browse-url)
(add-hook 'eww-after-render-hook 'eww-readable)

(setq catppuccin-flavor 'mocha)
(load-theme 'catppuccin :no-confirm)

(nerd-icons-xref-mode)
(add-hook 'dired-mode-hook 'nerd-icons-dired-mode)
(add-hook 'ibuffer-mode-hook 'nerd-icons-ibuffer-mode)
(nerd-icons-completion-mode)

(setq org-agenda-category-icon-alist
      `(("\\`inbox\\'"    ,(list (nerd-icons-faicon "nf-fa-inbox" :height 0.9)))
        ("\\`projects\\'" ,(list (nerd-icons-faicon "nf-fa-tasks"  :height 0.9)))))

(doom-modeline-mode 1)
(setq doom-modeline-height 25
      doom-modeline-bar-width 4
      doom-modeline-icon t
      doom-modeline-major-mode-icon t
      doom-modeline-major-mode-color-icon t
      doom-modeline-buffer-file-name-style 'truncate-upto-project
      doom-modeline-lsp t)

(add-hook 'server-after-make-frame-hook 'inhibit-mouse-mode)
(defvar web-search-history nil
  "History of queries entered with `web-search'.")

(defvar-keymap web-search-results-mode-map
  :parent special-mode-map
  "RET"       #'push-button
  "n"         #'forward-button
  "p"         #'backward-button
  "q"         #'quit-window)

(define-derived-mode web-search-results-mode special-mode "WebSearch"
  "Major mode for `web-search' results.")

(defun web-search--insert-result (title url content)
  "Inserts TITLE URL CONTENT as buttons."
  (insert-text-button (or title "(untitled)")
                      'face 'bold
                      'follow-link t
                      'help-echo (concat "Open " url)
                      'action (lambda (_) (browse-url url)))
  (insert "\n")
  (when (and content (not (string-empty-p content)))
    (insert content "\n"))
  (insert "\n"))

(defun web-search--results (data)
  "Return DATA's result list, whether wrapped in a \"results\" key or not."
  (let ((res (if (and (listp data) (assoc 'results data))
                 (alist-get 'results data)
               data)))
    (append res nil)))                ; vector -> list

(defun web-search--render (data)
  "Renders the search DATA in a readable way."
  (with-current-buffer (get-buffer-create "*web-search*")
    (let ((inhibit-read-only t))
      (erase-buffer)
      (let ((results (web-search--results data)))
        (if (null results)
            (insert "No results.\n")
          (dolist (r results)
            (web-search--insert-result (alist-get 'title r)
                                       (alist-get 'url r)
                                       (alist-get 'content r))))))
    (web-search-results-mode)
    (goto-char (point-min))
    (pop-to-buffer (current-buffer))))

(defun wttr ()
  "Get the current weather."
  (interactive)
  (request "https://wttr.in/Da_Nang"
    :success (cl-function
              (lambda (&key data &allow-other-keys)
                (with-current-buffer (get-buffer-create "*wttr*")
                  (view-mode -1)
                  (erase-buffer)
                  (insert data)
                  (xterm-color-colorize-buffer)
                  (view-mode 1)
                  (switch-to-buffer (current-buffer)))))))

(defun translate ()
  "Translate a region."
  (interactive)
  (let* ((text (buffer-substring-no-properties (region-beginning) (region-end)))
         (url "http://localhost:5000/translate"))
    (request url
      :method "POST"
      :data `(("source" . "auto") ("target" . "en") ("q" . ,text))
      :parser 'json-read
      :success (cl-function
                (lambda (&key data &allow-other-keys)
                  (with-current-buffer (get-buffer-create "*translate*")
                    (view-mode -1)
                    (erase-buffer)
                    (insert (assoc-default 'translatedText data))
                    (view-mode 1)
                    (pop-to-buffer (current-buffer))))))))

(defun web-search (query)
  "Search the web for QUERY."
  (interactive
   (list (read-string "Search query: " nil 'web-search-history)))
  (let* ((url "http://localhost:8080/search"))
    (request url
      :method "POST"
      :data (format "format=json&q=%s" query)
      :parser 'json-read
      :success (cl-function
                (lambda (&key data &allow-other-keys)
                  (web-search--render data))))))

(defun rebuild-nova ()
  "Rebuild nova."
  (interactive)
  (compile "cd ~/src/hosts.nix; tack update; nixos-rebuild switch --flake --sudo"))

(defun rebuild-vps ()
  "Rebuild vpsfree-ivand."
  (interactive)
  (compile "askpass | ssh vpsfree-ivand 'cd ~/src/vps.nix; git pull; tack materialize; sudo -S nixos-rebuild switch --flake'"))

;;; Final setup
(provide 'default)
;;; default.el ends here
