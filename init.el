;; -*- lexical-binding: t; -*-
;; (add-file-local-variable-prop-line 'lexical-binding t)

;;; Package wonderland
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
;; (package-install-selected-packages)
;; (package-upgrade-all)

;;; Directory definitions
(require 'f)
(defvar my/home-dir (f-full "~") "My home directory")
(defvar my/emacs-dir (f-join my/home-dir ".emacs.d") "My Emacs dot-directory")
(setq custom-file (f-join my/emacs-dir "custom.el"))
(load custom-file)
(setq backup-directory-alist `(("." . ,(f-join my/emacs-dir ".saves"))))

(defvar my/orghirn-dir (f-join my/home-dir "orghirn") "My orghirn directory")
(if (not (f-directory? my/orghirn-dir))
    (mkdir my/orghirn-dir))

(defvar my/assets-rel-dir "./assets/" "My assets directory")

;;; Required features
(require 'iedit)
(require 'wgrep)
(require 'simpleclip)
(require 'yascroll)
(require 'multiple-cursors)
(require 'plantuml-mode)

;;; multi-system handling
(defmacro system-dependent (gnulinux windows)
  "Run code depending on system-type."
  `(cond
    ((eq system-type 'gnu/linux) ,gnulinux)
    ((eq system-type 'windows-nt) ,windows)))

;;; Apperance
;; (dolist (font (x-list-fonts "*"))
;;   (insert (format "%s\n" font)))
(system-dependent
 (set-frame-font "-GOOG-Cousine-regular-normal-normal-*-19-*-*-*-m-0-iso10646-1" nil t)
 (set-frame-font "Cousine 11" nil t))
(add-hook 'text-mode-hook 'visual-line-mode)
(global-yascroll-bar-mode 1)

(use-package zenburn-theme
  :config
  (load-theme 'zenburn t))


;;; Global settings
(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(setq default-input-method 'latin-alt-postfix)
(setq-default indent-tabs-mode nil)
(setq confirm-kill-emacs 'y-or-n-p)

(add-hook 'write-file-hooks #'my/write-file-hook)
(put 'narrow-to-region 'disabled nil)
(delete-selection-mode t)
(simpleclip-mode t)

;;; Global Keys
(defvar linez-minor-mode-map
  (let ((map (make-sparse-keymap)))
					; Bewegung
    ;; (keymap-set map "M-s-<up>" #'my/move-line-up)
    ;; (keymap-set map "M-s-<down>" #'my/move-line-down)
					; Zeilenmanipulation
    (keymap-set map "C-S-<up>" #'my/duplicate-line-down)
    (keymap-set map "C-S-<down>" #'my/duplicate-line-up)
    (keymap-set map "M-k" #'kill-whole-line)
					; Umlaute
    (keymap-set map "M-;"  (lambda() (interactive) (insert "ö")))
    (keymap-set map "M-:"  (lambda() (interactive) (insert "Ö")))
    (keymap-set map "M-'"  (lambda() (interactive) (insert "ä")))
    (keymap-set map "M-\"" (lambda() (interactive) (insert "Ä")))
    (keymap-set map "M-["  (lambda() (interactive) (insert "ü")))
    (keymap-set map "M-{"  (lambda() (interactive) (insert "Ü")))
    (keymap-set map "M--"  (lambda() (interactive) (insert "ß")))
    map)
  "linez-minor-mode keymap.")

(define-minor-mode linez-minor-mode
  "A minor mode so that my key settings override annoying major modes."
  :init-value t
  :lighter " linez")

(linez-minor-mode t)

;; Deactivate stupid agenda cycle keys
(with-eval-after-load 'org
  (keymap-set org-mode-map "C-," nil)
  (keymap-set org-mode-map "C-'" nil)
  (keymap-set org-mode-map "S-<return>" #'my/insert-checklist-next-line)
  ;; Heading movement
  (keymap-set org-mode-map "C-<up>" #'org-previous-visible-heading)
  (keymap-set org-mode-map "C-<down>" #'org-next-visible-heading)
  (keymap-set org-mode-map "C-M-<up>" #'my/org-backward-heading)
  (keymap-set org-mode-map "C-M-<down>" #'org-forward-heading-same-level)
  (keymap-set org-mode-map "C-M-<right>" #'my/org-down-element)
  (keymap-set org-mode-map "C-M-<left>" #'org-up-element)
  (keymap-set org-mode-map "C-<tab>" #'org-cycle)
  (keymap-set org-mode-map "<home>" #'my/org-backwards-up)
  (keymap-set org-mode-map "<end>" (lambda () (interactive) (org-end-of-subtree)))
  ;; Link movement
  (keymap-set org-mode-map "M-n" #'org-next-link)
  (keymap-set org-mode-map "M-p" #'org-previous-link))

;; Open Config File
(keymap-global-set "C-x ," (lambda() (interactive)(find-file user-init-file)))

;; Movement
(keymap-global-set "C-S-n" (lambda() (interactive)(next-line 10)))
(keymap-global-set "C-S-p" (lambda() (interactive)(previous-line 10)))

;; Editing
(keymap-global-set "M-i" #'iedit-mode) ; When in iedit-mode: C-' | region M-i
(keymap-global-set "C-c b" #'my/add-outer-box)
(keymap-global-set "M-\\" #'my/kill-whitespace)
(keymap-global-set "C-;" #'comment-line)

;; Special operations
(keymap-global-set "C-c s" #'my/separate-headings)
(keymap-global-set "C-c d" #'my/browse-file-directory)
(keymap-global-set "C-c e" #'ediff-current-file)

;; Dynamic Modes
(keymap-global-set "C-c m l" #'display-line-numbers-mode)
(keymap-global-set "C-c m w" #'whitespace-mode)
(keymap-global-set "C-c m h" #'hl-line-mode)
(keymap-global-set "C-c m d" #'highlight-changes-mode)


;;; Org
(require 'org)
(require 'ol)
(require 'org-appear)
(require 'org-bullets)
(require 'org-indent)
(require 'org-roam)
(require 'org-roam-ui)

(add-hook 'org-mode-hook #'org-appear-mode)
(add-hook 'org-mode-hook #'org-indent-mode)
(add-hook 'org-mode-hook #'org-bullets-mode)
;; (add-hook 'org-babel-after-execute-hook #'org-redisplay-inline-images)

(setq prettify-symbols-unprettify-at-point 'nil)
(defun my/case-insensitive-alist (alist)
  (append alist (mapcar (lambda (elem)
                          (cons (s-upcase (car elem)) (cdr elem)))
                        alist)))
(defun my/org-prettify-keywords ()
  (setq-local prettify-symbols-alist
              (my/case-insensitive-alist
               '(("#+title:"      . "§")
                 ("#+author:"     . "©")
                 ("#+date:"       . "æ")
                 ("#+name:"       . "†")
                 ("#+begin_src"   . "»")
                 ("#+end_src"     . "«")
                 ("#+results:"    . "⇒"))))
  (prettify-symbols-mode 1))
(add-hook 'org-mode-hook #'my/org-prettify-keywords)

;; Faces
(set-face-attribute 'org-ellipsis nil :underline nil)
(set-face-attribute 'org-drawer nil :foreground "LightSkyBlue" :height 0.8)
(set-face-attribute 'org-document-title nil :height 1.2)
(set-face-attribute 'org-level-1 nil :foreground "NavajoWhite1")
(set-face-attribute 'org-level-2 nil :foreground "honeydew1")
(set-face-attribute 'org-level-3 nil :foreground "LavenderBlush1")
(set-face-attribute 'org-level-4 nil :foreground "NavajoWhite2")
(set-face-attribute 'org-level-5 nil :foreground "honeydew2")
(set-face-attribute 'org-level-6 nil :foreground "LavenderBlush2")
(set-face-attribute 'org-block nil :background "gray21")
(set-face-attribute 'org-code nil :foreground "GhostWhite" :box nil)
(set-face-attribute 'org-verbatim nil :foreground "gainsboro" :box t)

(setq org-hide-emphasis-markers t)
(setq org-ellipsis (format " %c" 9660))
(setq org-hide-leading-stars t)
(setq org-bullets-bullet-list '("▣" "▶" "◉" "▪" "▸" "◦"))
(setq org-pretty-entities nil)

;; Variables
(setq org-startup-folded 'nofold)
(setq org-cycle-hide-block-startup t)
(setq org-return-follows-link t)
(setq org-goto-auto-isearch nil)

(setq org-file-apps
      '(("\\.pdf\\'" . system)
        (directory . emacs)
        ("\\.x?html\\'" . system)
        ("\\.jpe?g\\'" . system)
        ("\\.png\\'" . system)
        ("\\.xls[xm]\\'" . system)
        ("\\.bat\\'" . system)
        (auto-mode . emacs)))

(setq org-special-ctrl-a/e t)

(with-eval-after-load 'org
  (org-babel-do-load-languages 'org-babel-load-languages
                               '((emacs-lisp . t) (C . t) (plantuml . t) (shell . t))))
(setq org-confirm-babel-evaluate nil)
(setq org-src-fontify-natively t
      org-src-tab-acts-natively t
      org-edit-src-content-indentation 1)

(setq org-todo-keywords
      '((sequence "TODO(t)" "|" "DONE(d)" "RJCT(r)")
        (sequence "OPEN(o)" "WAIT(z)" "WORK(w)" "VIEW(v)" "|" "FNSH(f)")))
(setq org-todo-keyword-faces
      '(("INFO" . "lavender blush")
        ("TODO" . org-todo)
        ("OPEN" . "lavender blush")
        ("WORK" . org-todo)
        ("WAIT" . "light sky blue")
        ("VIEW" . "light goldenrod")))
(setq org-enforce-todo-dependencies t)
(setq org-log-done 'time)
(setq org-hierarchical-todo-statistics nil)
(setq org-use-fast-todo-selection 'expert)

(setq org-tags-column -100)
(setq org-auto-align-tags t)

(setq org-priority-default 65)
(setq org-priority-faces
      '((65 . "red")
        (66 . "dark orange")
        (67 . "gold")
        (68 . "khaki")
        (69 . "dark khaki")))
(setq org-priority-lowest 69)

;; Functions
(setf (cdr (assoc 'file org-link-frame-setup)) 'find-file)

(defun my/org-cycle-hide-blocks (state)
  "Re-hide all blocks after a visibility state change."
  (when (derived-mode-p 'org-mode)
    (org-fold-hide-block-all)))
(add-hook 'org-cycle-hook #'org-cycle-hide-drawers)
;; (add-hook 'org-cycle-hook #'my/org-cycle-hide-blocks)

(defun my/at-org-link ()
  "Determines if point is at an org link."
  (interactive)
  (let* ((link (org-element-lineage (org-element-context) '(link) t))
         (type (org-element-property :type link))
         (path (org-element-property :path link))
         (url (concat type ":" path)))
    (if (not type)
	nil
      url)))

(defun my/org-link-copy ()
  "Extract URL from org-mode link and add it to kill ring."
  (interactive)
  (let ((url (my/at-org-link)))
    (when url
      (kill-new url)
      (simpleclip-set-contents (substring-no-properties (car kill-ring)))
      (message "Copied URL."))))

(keymap-set org-mode-map "C-x C-l" #'my/org-link-copy)
(keymap-global-set "C-c l" #'org-store-link)

;; Org-mouse
(setq mouse-1-click-follows-link nil)
(setq org-mouse-1-follows-link nil)

(defun my/org-link-copy-mouse (ev)
  (interactive "e")
  (mouse-set-point ev)
  (my/org-link-copy))

(defun my/mouse-link-preview (ev)
  "Toogle link preview by mouse event"
  (interactive "e")
  (mouse-set-point ev)
  (when (and (string-equal major-mode "org-mode") (my/at-org-link))
    (org-link-preview)))

(keymap-set global-map    "<mouse-1>" #'my/mouse-link-preview)
(keymap-set org-mouse-map "<mouse-2>" #'ignore)
(keymap-set org-mouse-map "<down-mouse-2>" #'my/org-link-copy-mouse)
(keymap-set org-mouse-map "<mouse-3>" #'org-open-at-mouse)

(org-link-set-parameters "alm"
                         :follow (lambda (label) (browse-url (concat "alm:" label))))

(setq org-default-notes-file (f-join my/orghirn-dir "notes.org"))
(setq org-capture-templates
      '(("t" "Todo" entry (file+headline org-default-notes-file "Schnellnotizen")
         "* TODO %?\n  %U\n  %a")))
;; We don't need this file right now
;; (keymap-global-set "C-c c" (lambda () (interactive (org-capture nil "t"))))
;; (keymap-global-set "C-c n n" (lambda() (interactive)(find-file org-default-notes-file)))

(defun my/create-link-name (str)
  (let ((ending (replace-regexp-in-string "[\?#].*$" "" (replace-regexp-in-string "^.*/" "" str))))
    (cond
     ((string-match "merge_requests" str) (concat "MR" ending))
     (t ending))))

(defun my/clipboard-insert-link (start end)
  (interactive "R")
  (let* ((link (simpleclip-get-contents))
	 (link-name
	  (cond
	   ((use-region-p) (buffer-substring start end))
	   (t (my/create-link-name link)))))
    (org-insert-link nil link link-name)))

(keymap-set org-mode-map "C-c C-x C-l" #'my/clipboard-insert-link)

(defun my/clipboard-insert-picture (identifier)
  (interactive "sIdentifier: ")
  (if (not (f-directory? my/assets-rel-dir))
    (mkdir my/assets-rel-dir))
  (let* ((filename (f-join my/assets-rel-dir (concat  identifier ".png")))
	 (command-line
          (system-dependent
            (concat "xclip -selection clipboard -t image/png -o > \"" filename "\"")
            "TODO")))
    (message command-line)
    (shell-command command-line)
    (insert (concat "#+name: fig:" identifier))
    (newline)
    (insert (concat "[[file:" filename "]]"))))

(keymap-set org-mode-map "C-c C-x C-p" #'my/clipboard-insert-picture)

(defvar my/org-toggle-blocks nil)
(defun my/org-toggle-blocks ()
  (interactive)
  (if my/org-toggle-blocks
      (progn
        (org-fold-hide-block-all)
        (org-fold-hide-drawer-all))
    (progn
      (org-fold-show-all)
      (org-fold-hide-drawer-all)))
  (setq my/org-toggle-blocks (not my/org-toggle-blocks)))

(defvar my/org-toggle-inline-images nil)
(defun my/org-toggle-inline-images ()
  (interactive)
  (if my/org-toggle-inline-images
      (org-link-preview-clear)
    (org-link-preview-region))
  (setq my/org-toggle-inline-images (not my/org-toggle-inline-images)))

(keymap-set org-mode-map "<f5>" #'my/org-toggle-blocks)
(keymap-set org-mode-map "<f6>" #'my/org-toggle-inline-images)

(defun my/org-sort-headings ()
  "Sort headings in current buffer by TODO state."
  (interactive)
  (mark-whole-buffer)
  (org-sort-entries nil ?o nil nil nil nil)
  (save-buffer))

(keymap-set org-mode-map "C-c 6" #'my/org-sort-headings)

(defun my/org-roam-open (title)
  "Open the org-roam node specified by TITLE."
  (org-roam-node-open (org-roam-node-from-title-or-alias title)))

(keymap-global-set "<f9>" (lambda () (interactive) (my/org-roam-open "Hirn")))


;; org-roam
(setq org-roam-directory my/orghirn-dir)
(setq org-roam-completion-everywhere t)

(setq org-roam-capture-templates
      '(("d" "default" plain "%?"
         :target (file+head "%<%Y%m%d>-${slug}.org"
                            "#+title: ${title}\n")
         :unnarrowed t)))

(keymap-global-set "C-c n l" #'org-roam-buffer-toggle)
(keymap-global-set "C-c n i" #'org-roam-node-insert)
(keymap-global-set "C-c n c" #'org-roam-capture)
(keymap-global-set "C-c n w" #'org-roam-ui-mode)
(keymap-global-set "C-c n e" #'org-roam-extract-subtree)

(org-roam-db-autosync-mode)


;;; Projekt "Tagesknoten"
(setq org-roam-dailies-directory "tagesknoten/")
(setq tagesknoten-dir (f-join org-roam-directory org-roam-dailies-directory))
(keymap-global-set "C-c n d" org-roam-dailies-map)

(setq org-roam-dailies-capture-templates
      '(("d" "default" entry "* TODO %?"
         :target (file+head "%<%Y-%m-%d>-Tagesknoten.org" "#+title: Tagesknoten vom %<%A den %d. %b %Y>\n")
	 :prepend t)))

(keymap-global-set "C-c c" #'org-roam-dailies-capture-today)

(defun my/org-roam-dailies-goto-today ()
  "Go to today, or create if non existent."
  (interactive)
  (let* ((dailies (org-roam-dailies--list-files))
         (position
          (cl-position-if (lambda (candidate)
                            (string-match-p (format-time-string "%Y-%m-%d") candidate))
                          dailies))
         note)
    (if position
        (progn
          (setq note (nth position dailies))
          (find-file note))
      (org-roam-dailies-goto-today))))

(defun my/org-roam-dailies-goto-previous-note ()
  "Go to previous dailies note"
  (interactive)
  (if (and (buffer-file-name) (org-roam-dailies--daily-note-p))
      (org-roam-dailies-goto-previous-note)
    (my/org-roam-dailies-goto-today)))

(defun my/org-roam-dailies-goto-next-note ()
  "Go to previous dailies note"
  (interactive)
  (if (and (buffer-file-name) (org-roam-dailies--daily-note-p))
      (org-roam-dailies-goto-next-note)
    (my/org-roam-dailies-goto-today)))

(keymap-global-set "<f7>" #'my/org-roam-dailies-goto-previous-note)
(keymap-global-set "<f8>" #'my/org-roam-dailies-goto-next-note)
(keymap-global-set "M-<f7>" #'my/org-roam-dailies-goto-today)
(keymap-global-set "M-<f8>" #'my/org-roam-dailies-goto-today)

(defun my/org-roam-node-find-no-dailies ()
  "Like org-roam-node-find but hies nodes tagged :tagesknoten:"
  (interactive)
  (org-roam-node-find
   nil ;; OTHER-WINDOW
   nil ;; INITIAL-INPUT
   (lambda (node)
     (not (org-roam-dailies--daily-note-p (org-roam-node-file node))))))

(keymap-global-set "C-c n f" #'my/org-roam-node-find-no-dailies)

(defun my/pred-org-roam-dailies (file)
  "Check if the FILE qualifies for inclusion."
  (let ((basename (f-base file)))
    (string-match "\\(.*\\)-Tagesknoten" basename)
    (let ((basename-date (match-string 1 basename)))
          ;; if the date corresponding to the name of the file falls above date-min,
          ;; return the (complete) file
          (when (string< date-min basename-date)
            file))))

;; org agenda
(defun my/filter-org-roam-dailies (dir date-min)
  "Filter the list of files in DIR that have a `.org' suffix. They are all
 supposed to have names of the form \"YYYY-MM-DD-Tagesknoten.org\". We only
 accept those whose names have a date part that are after `START-DATE' (inklusive)."

  (cl-flet ((my/pred-org-roam-dailies (file)
              "Check if the FILE qualifies for inclusion."
              (save-match-data
                (let* ((fname (f-base file))
                       (_ (string-match "\\(.*\\)-Tagesknoten" fname))
                       (basename-date (match-string 1 fname)))
                  ;; if the date corresponding to the name of the file falls above date-min,
                  ;; return the (complete) file
                  (when (or (string= date-min basename-date) (string< date-min basename-date))
                    file)))))
    (delq nil
          (mapcar #'my/pred-org-roam-dailies (directory-files dir t "\\.org\\'")))))

(setq org-agenda-files (cons my/orghirn-dir (my/filter-org-roam-dailies tagesknoten-dir "2026-02-04")))
(keymap-global-set "C-c a" #'org-agenda)

(setq org-agenda-prefix-format
      '((agenda . "%-30c%?-30t% s")
	(timeline . "% s")
	(todo . "%-30c")
	(tags . "%-30c")
	(search . "%-30c")))

(setq org-agenda-deadline-leaders  '("!D!: " "D%2d: " ""))
(setq org-agenda-scheduled-leaders '("" "S%3d: "))

(setq org-agenda-custom-commands
      '(("c" todo "TODO") ;; (1) (3) (4)
        ;; ...other commands here
        ))


;;; Used other features/packages

;; ediff
(defvar my/ediff-last-winconfig nil)

(defun my/store-pre-ediff-winconfig ()
  (setq my/ediff-last-winconfig (current-window-configuration)))

(defun my/restore-pre-ediff-winconfig ()
  (when (window-configuration-p my/ediff-last-winconfig)
    (set-window-configuration my/ediff-last-winconfig)
    (setq my/ediff-last-winconfig nil)))

(add-hook 'ediff-before-setup-hook #'my/store-pre-ediff-winconfig)
(add-hook 'ediff-quit-hook #'my/restore-pre-ediff-winconfig)

;; ace-window
(use-package ace-window
  :ensure t
  :custom
  (aw-scope 'visible)
  :bind
  (("M-o" . ace-window)))

;; dired  https://www.jamescherti.com/emacs-dired-configuration/
(setq dired-listing-switches "-alhD")
(setq dired-kill-when-opening-new-dired-buffer t)
(setq dired-movement-style 'cycle-files)
(setq dired-auto-revert-buffer 'dired-directory-changed-p)
(setq dired-vc-rename-file t)
(setq dired-deletion-confirmer 'y-or-n-p
      dired-recursive-deletes 'top
      dired-clean-confirm-killing-deleted-buffers nil)
(setq dired-recursive-copies 'always
      dired-create-destination-dirs 'ask)

;; PlantUML
(add-to-list 'org-src-lang-modes '("plantuml" . plantuml))
(plantuml-set-output-type "svg")

(setq plantuml-default-exec-mode 'jar)
(setq plantuml-jar-path (f-join my/home-dir "plantuml.jar"))
(setq org-plantuml-jar-path (f-join my/home-dir "plantuml.jar"))
(keymap-set org-mode-map "C-c i p" #'my/insert-plantuml-block)

;; avy
(use-package avy
  :ensure t
  :custom
  (avy-timeout-seconds 0.4)
  :bind
  ("M-j" . #'avy-goto-char-timer))

;; multiple-cursor
(keymap-global-set "C-S-c C-S-c" 'mc/edit-lines)
(keymap-global-set "C->" 'mc/mark-next-like-this)
(keymap-global-set "C-<" 'mc/mark-previous-like-this)

;; VOMEC stack https://lambdaland.org/posts/2024-05-30_top_emacs_packages/
;; Vertico + Orderless + Marginalia + Embark + Consult + Corfu + Cape

;; Vertico
(use-package vertico
  :custom
  (vertico-cycle t)
  :init
  (vertico-mode)
  ;; (vertico-reverse-mode)
  )

;; consult
(keymap-set global-map "C-x b" #'consult-buffer)
(keymap-set global-map "C-c r" #'consult-ripgrep)

(use-package consult-org-roam
   :ensure t
   :after org-roam
   :custom
   (consult-org-roam-grep-func #'consult-ripgrep)
   (consult-org-roam-buffer-narrow-key ?r)
   (consult-org-roam-buffer-after-buffers t)
   :config
   (consult-customize
    consult-org-roam-forward-links
    :preview-key "M-.")
   (consult-org-roam-mode 1)
   :bind
   ("C-c n b" . #'consult-org-roam-backlinks)
   ("C-c n l" . #'consult-org-roam-forward-links)
   ("C-c n r" . #'consult-org-roam-search))

;; orderless
(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil)
  (completion-pcm-leading-wildcard t))

;; marginalia
(use-package marginalia
  :custom
  (marginalia-align 'right)
  :bind
  (:map minibuffer-local-map
        ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode))

;; corfu
;; Corfu Konfiguration
(setq tab-always-indent 'complete)
(use-package corfu
  :custom
  (corfu-cycle t)                ; Durch Kandidaten durchschleifen
  (corfu-separator ?\s)          ; Trennzeichen für Orderless (optional)
  (corfu-preview-current nil)
  (corfu-quit-no-match 'separator)
  (corfu-quit-at-boundary 'separator)
  :init
  (global-corfu-mode)
  (corfu-popupinfo-mode))

;; Use Dabbrev with Corfu!
(use-package dabbrev
  ;; Swap M-/ and C-M-/
  :bind (("M-/" . dabbrev-completion)
         ("C-M-/" . dabbrev-expand))
  :config
  (add-to-list 'dabbrev-ignored-buffer-regexps "\\` ")
  (add-to-list 'dabbrev-ignored-buffer-modes 'authinfo-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'doc-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'pdf-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'tags-table-mode))

;; cape
(use-package cape
  :bind ("C-c p" . cape-prefix-map)
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev 20)
  (add-hook 'completion-at-point-functions #'cape-file 20)
  ;; (add-hook 'completion-at-point-functions #'cape-history)
  ;; ...
  )

;; embark
(use-package embark
  :ensure t
  :bind
  (("C-." . embark-act)         ;; pick some comfortable binding
;   ("C-;" . embark-dwim)        ;; good alternative: M-.
   ("C-h B" . embark-bindings)) ;; alternative for `describe-bindings'
  :init
  ;; Optionally replace the key help with a completing-read interface
  (setq prefix-help-command #'embark-prefix-help-command)
  :config
  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package embark-consult
  :ensure t)

;; paredit
(use-package paredit
  :ensure t
  :hook ((emacs-lisp-mode     . paredit-mode)
         (lisp-mode           . paredit-mode)
         (scheme-mode         . paredit-mode)
         (clojure-mode        . paredit-mode)
         (clojure-script-mode . paredit-mode)))


;;; My custom functions

;; org efficiency
(defun my/insert-checklist-next-line ()
  "Starts a new line with org checklist"
  (interactive "*")
  (end-of-line)
  (cond
   ((org-at-heading-p)
    (org-return)
    (insert "- [ ] "))
   ((org-at-item-p)
    (org-insert-todo-heading 1))))

(defun my/org-backwards-up ()
  "Go backwards to previous heading, or - if already at heading - upwards."
  (interactive)
  (if (org-at-heading-p)
      (if (bolp)
          (org-up-heading 1)
        (beginning-of-line))
    (org-previous-visible-heading 1)))

(defun my/org-backward-heading ()
  "Go down to the next item level in list."
  (interactive)
  (if (org-at-heading-p)
      (org-backward-heading-same-level 1)
    (org-previous-visible-heading 1)))

(defun my/org-down-element ()
  "Go down a level of heading."
  (interactive)
  (let ((level (or (org-current-level) 0)))
    (org-down-element)
    (unless (org-at-heading-p)
      (org-next-visible-heading 1)
      (when (>= level (or (org-current-level) 0))
        (org-previous-visible-heading 1)
        (org-down-element)))))

;; Fancy cursor movements
(defun my/move-line (n)
  "Move the current line up or down by N lines."
  (interactive "p")
  (setq col (current-column))
  (beginning-of-line) (setq start (point))
  (end-of-line) (forward-char) (setq end (point))
  (let ((line-text (delete-and-extract-region start end)))
    (forward-line n)
    (insert line-text)
    ;; restore point to original column in moved line
    (forward-line -1)
    (forward-char col)))

(defun my/move-line-up (n)
  "Move the current line up by N lines."
  (interactive "p")
  (my/move-line (if (null n) -1 (- n))))

(defun my/move-line-down (n)
  "Move the current line down by N lines."
  (interactive "p")
  (my/move-line (if (null n) 1 n)))

(defun my/duplicate-line-up (n)
  "Duplicate the current line up by N lines."
  (interactive "p")
  (customize-set-value 'duplicate-line-final-position -1)
  (duplicate-line n))

(defun my/duplicate-line-down (n)
  "Duplicate the current line down by N lines."
  (interactive "p")
  (customize-set-value 'duplicate-line-final-position 0)
  (duplicate-line n))

;; editing
(defun my/trailing-whitespace-handling ()
  "Ensure empty line at end of buffer"
  (interactive)
  (save-mark-and-excursion
    (save-window-excursion
      (save-restriction
        (save-match-data
          (delete-trailing-whitespace)
          (end-of-buffer)
          (if (eq ?\n (char-before))
              (progn
                (backward-char)
                (unless (eq ?\n (char-before))
                  (insert-char ?\n)))
            (insert-char ?\n 2)))))))

(defun my/write-file-hook ()
  "Personal hook for writing files"
  (interactive)
  (when (and (buffer-file-name) (org-roam-dailies--daily-note-p))
    (my/separate-headings))
  (my/trailing-whitespace-handling))

(defun my/separate-headings ()
  "Add a separator line between all org-headings"
  (interactive "*")
  (save-mark-and-excursion
    (org-map-entries
     (lambda ()
       (cond
	((and  (char-equal (char-before) ?\n)
	       (char-equal (char-before (- (point) 1)) ?\n))
	 nil)
	('t
	 (insert-char ?\n)))
       (org-next-visible-heading 1)
       (setq org-map-continue-from (point)))
     t nil)))

(defun my/kill-whitespace ()
  "Kill the whitespace between two non-whitespace characters"
  (interactive "*")
  (save-excursion
    (save-restriction
      (save-match-data
        (progn
          (re-search-backward "[^ \t\r\n]" nil t)
          (re-search-forward "[ \t\r\n]+" nil t)
          (replace-match "" nil nil))))))

(defun my/browse-file-directory ()
  "Open the current file's directory however the OS would."
  (interactive)
  (if default-directory
      (browse-url (f-full default-directory))
    (error "No `default-directory' to open")))

(defun my/insert-plantuml-block (x)
  "Insert a prefilled plantuml code block"
  (interactive "sInsert planuml block with name: ")
  (insert (replace-regexp-in-string "%s" x "\
#+name: %s
#+begin_src plantuml :file %s.svg
  @startuml
  !theme crt-amber
  skinparam packageStyle frame
  scale 1.5

  agent A #DarkSlateGray
  agent B #Navy
  agent C #Maroon

  A --> B : 1:1
  B .> C
  A *-- C

  @enduml
#+end_src"))
  (newline))

(defun my/add-outer-box ()
  "Adds square brackets around thing at point"
  (interactive "*")
  (save-excursion
    (save-restriction
      (save-match-data
        (let* ((start (progn (skip-chars-backward "^\s(){}\n") (point)))
               (end   (progn (skip-chars-forward "^\s(){}\n") (point)))
               (text  (buffer-substring-no-properties start end)))
          (when text
            (goto-char start)
            (insert "[")
            (goto-char (+ end 1))
            (insert "]")))))))

;; Programming
(defun my/code-executor ()
  "Compile & Execute the currently open source code buffer"
  (interactive)
  (save-buffer)
  (let* ((file (buffer-file-name))
         (filename (f-no-ext file))
         (filetype (f-ext file)))
    (cond
     ((string-match-p (regexp-quote "rs") filetype)
      (async-shell-command (format "cargo run"))))))

(keymap-global-set "C-c C-r" #'my/code-executor)

(defun display-prefix (arg)
  "Display the value of the raw prefix arg."
  (interactive "P")
  (message "%s" arg))

;; git
(defun my/magit-full-commit ()
  "Stage all tracked and untracked files"
  (interactive)
  (save-some-buffers t)
  (call-interactively (lambda () (interactive) (magit-stage-modified '(4))))
  (sleep-for 2)
  (call-interactively #'magit-commit-create))

(keymap-global-set "C-c v" #'my/magit-full-commit)

;; Insert files
(defun my/insert-files-of-folder (dir)
  (interactive "D")
  (mapc (lambda (path)
	    (if (f-file? path)
		(insert-file-contents path)))
	(directory-files dir t)))


;;; Startup (cannot use global variables)
(defun my/orghirn-fn (switch)
  (desktop-read "~/.emacs.d"))

;; CLI parsing
(add-to-list 'command-switch-alist '("-orghirn" . my/orghirn-fn))

