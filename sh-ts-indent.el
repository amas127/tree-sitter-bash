;;; sh-ts-indent.el --- Tree-sitter indentation for bash-ts-mode and sh-mode -*- lexical-binding: t; -*-

;;; Commentary:
;; Replaces sh-script.el's SMIE indenter in `bash-ts-mode' and bash/sh
;; `sh-mode' buffers with Emacs's built-in `treesit-indent', avoiding SMIE
;; errors and mis-indentation on Bash 5.3 in-process command substitutions
;; (${ ...; } and ${| ...; }).
;;
;; Usage in your init.el:
;;   (load "/path/to/sh-ts-indent.el")
;; or put this file on your `load-path' and add:
;;   (require 'sh-ts-indent)
;;   (sh-ts-indent-enable)

;;; Code:

(require 'treesit)
(require 'sh-script)

(defvar-local sh-ts-indent--active nil
  "Non-nil when `sh-ts-indent' has configured the current buffer.")

(defvar-local sh-ts-indent--saved-indent-line nil
  "Saved `(LOCAL-P . VALUE)' for `indent-line-function'.")

(defvar-local sh-ts-indent--saved-indent-region nil
  "Saved `(LOCAL-P . VALUE)' for `indent-region-function'.")

(defvar-local sh-ts-indent--saved-rules nil
  "Saved `(LOCAL-P . VALUE)' for `treesit-simple-indent-rules'.")

(defvar-local sh-ts-indent--created-parser nil
  "Tree-sitter parser created by `sh-ts-indent', if any.")

(defun sh-ts-indent--rules ()
  "Return `treesit-simple-indent-rules' for Bash/sh."
  `((bash
     ((parent-is "program") column-0 0)
     ((node-is ")") parent-bol 0)
     ((node-is "}") parent-bol 0)
     ((node-is "fi") parent-bol 0)
     ((node-is "done") grand-parent 0)
     ((node-is "esac") parent-bol 0)
     ((node-is "else_clause") parent-bol 0)
     ((node-is "elif_clause") parent-bol 0)
     ((node-is ";;") parent-bol sh-basic-offset)
     ((parent-is "heredoc_body") no-indent 0)
     ((parent-is "string") no-indent 0)
     ((parent-is "raw_string") no-indent 0)
     ((parent-is "command_substitution") parent-bol sh-basic-offset)
     ((parent-is "compound_statement") parent-bol sh-basic-offset)
     ((parent-is "subshell") parent-bol sh-basic-offset)
     ((parent-is "do_group") grand-parent sh-basic-offset)
     ((parent-is "if_statement") parent-bol sh-basic-offset)
     ((parent-is "elif_clause") parent-bol sh-basic-offset)
     ((parent-is "else_clause") parent-bol sh-basic-offset)
     ((parent-is "case_statement") parent-bol sh-basic-offset)
     ((parent-is "case_item") parent-bol sh-basic-offset)
     ((parent-is "array") parent-bol sh-basic-offset)
     ((parent-is "ERROR") prev-line 0)
     (no-node parent-bol sh-basic-offset))))

(defun sh-ts-indent--save-var (sym)
  "Return `(LOCAL-P . VALUE)' for buffer-local state of SYM."
  (cons (local-variable-p sym) (symbol-value sym)))

(defun sh-ts-indent--restore-var (sym saved)
  "Restore SYM from SAVED `(LOCAL-P . VALUE)'."
  (if (car saved)
      (set (make-local-variable sym) (cdr saved))
    (kill-local-variable sym)))

(defun sh-ts-indent--eligible-p ()
  "Return non-nil if the current buffer should use `sh-ts-indent'."
  (and (or (derived-mode-p 'bash-ts-mode)
           (and (derived-mode-p 'sh-mode)
                (memq sh-shell '(bash sh))))
       (treesit-ready-p 'bash t)))

(defun sh-ts-indent--teardown ()
  "Restore indentation settings previously modified by `sh-ts-indent-setup'."
  (when sh-ts-indent--active
    (when (eq indent-line-function #'treesit-indent)
      (sh-ts-indent--restore-var 'indent-line-function sh-ts-indent--saved-indent-line))
    (when (eq indent-region-function #'treesit-indent-region)
      (sh-ts-indent--restore-var 'indent-region-function sh-ts-indent--saved-indent-region))
    (sh-ts-indent--restore-var 'treesit-simple-indent-rules sh-ts-indent--saved-rules)
    (when (and sh-ts-indent--created-parser
               (not (derived-mode-p 'bash-ts-mode))
               (memq sh-ts-indent--created-parser (treesit-parser-list)))
      (treesit-parser-delete sh-ts-indent--created-parser))
    (remove-hook 'change-major-mode-hook #'sh-ts-indent--teardown t)
    (kill-local-variable 'sh-ts-indent--active)
    (kill-local-variable 'sh-ts-indent--saved-indent-line)
    (kill-local-variable 'sh-ts-indent--saved-indent-region)
    (kill-local-variable 'sh-ts-indent--saved-rules)
    (kill-local-variable 'sh-ts-indent--created-parser)))

;;;###autoload
(defun sh-ts-indent-setup ()
  "Configure tree-sitter indentation in `bash-ts-mode' or bash/sh `sh-mode'.
If the buffer was previously configured by `sh-ts-indent' and is no longer
a Bash/sh buffer (e.g., after `sh-set-shell' switches to zsh), restore its
prior indentation settings."
  (if (sh-ts-indent--eligible-p)
      (progn
        (unless sh-ts-indent--active
          (setq sh-ts-indent--saved-indent-line (sh-ts-indent--save-var 'indent-line-function)
                sh-ts-indent--saved-indent-region (sh-ts-indent--save-var 'indent-region-function)
                sh-ts-indent--saved-rules (sh-ts-indent--save-var 'treesit-simple-indent-rules)
                sh-ts-indent--active t))
        (unless (or (derived-mode-p 'bash-ts-mode)
                    (treesit-parser-list nil 'bash))
          (setq sh-ts-indent--created-parser (treesit-parser-create 'bash)))
        (add-hook 'change-major-mode-hook #'sh-ts-indent--teardown nil t)
        (setq-local treesit-simple-indent-rules (sh-ts-indent--rules))
        (setq-local indent-line-function #'treesit-indent)
        (setq-local indent-region-function #'treesit-indent-region))
    (sh-ts-indent--teardown)))

;;;###autoload
(defun sh-ts-indent-enable ()
  "Enable tree-sitter indentation for `bash-ts-mode' and bash/sh `sh-mode'."
  (interactive)
  (add-hook 'bash-ts-mode-hook #'sh-ts-indent-setup)
  (add-hook 'sh-mode-hook #'sh-ts-indent-setup)
  (add-hook 'sh-set-shell-hook #'sh-ts-indent-setup)
  (dolist (buf (buffer-list))
    (with-current-buffer buf
      (when (derived-mode-p 'bash-ts-mode 'sh-mode)
        (sh-ts-indent-setup)))))

;;;###autoload
(defun sh-ts-indent-disable ()
  "Disable tree-sitter indentation for `bash-ts-mode' and `sh-mode'."
  (interactive)
  (remove-hook 'bash-ts-mode-hook #'sh-ts-indent-setup)
  (remove-hook 'sh-mode-hook #'sh-ts-indent-setup)
  (remove-hook 'sh-set-shell-hook #'sh-ts-indent-setup)
  (dolist (buf (buffer-list))
    (with-current-buffer buf
      (sh-ts-indent--teardown))))

(sh-ts-indent-enable)

(provide 'sh-ts-indent)
;;; sh-ts-indent.el ends here
