;;; messaging.el --- Mail, IRC and Telegram -*- lexical-binding: t; -*-

;;; Commentary:
;; Notmuch, ERC, and Telega configuration.

;;; Code:

(require 'code-intelligence)
(require 'pass-integration)
;; Telega inherits `browse-url-handlers', which media-playback populates.
(require 'media-playback)

(defun telega-root-goto-first-chat (&rest _)
  "Move point to the first chat in the telega root buffer."
  (let ((root (telega-root--buffer)))
    (when (buffer-live-p root)
      (with-current-buffer root
        (goto-char (point-min))
        (ignore-errors
          (telega-root-next-match-p 'is-known 1))))))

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
                 :password (password-store-get "soc/matrix.idimitrov.dev/ivan"))
  (ement-room-self-insert-mode t)
  (setq ement-room-send-message-filter 'ement-room-send-org-filter))

(defun messaging-init ()
  "Configure mail and messaging."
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

  (setq telega-use-images t
        telega-emoji-font-family (font-spec :family "Noto Color Emoji")
        telega-emoji-use-images nil
        telega-chat-input-markups '("markdown2" "org" nil)
        telega-msg-save-dir "~/dl/telega"
        telega-browse-url-alist browse-url-handlers
        telega-open-message-as-file '(video)
        telega-open-file-function #'telega-xdg-open)

  (auto-image-file-mode 1)
  (add-hook 'telega-load-hook 'telega-notifications-mode)
  (add-hook 'telega-load-hook 'telega-autoplay-mode)
  (add-hook 'telega-chat-mode-hook 'telega-completions-setup-capf)
  (add-hook 'telega-chat-mode-hook #'company-dictionary-mode)
  (add-hook 'telega-chats-fetched-hook #'telega-root-goto-first-chat)

  (require 'telega)
  (with-eval-after-load 'ement
    (setopt ement-room-use-variable-pitch t)))

(unless noninteractive
  (messaging-init))

(provide 'messaging)
;;; messaging.el ends here
