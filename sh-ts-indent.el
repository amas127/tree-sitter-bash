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

(defun sh-ts-indent--rules ()
  "Return `treesit-simple-indent-rules' for Bash/sh."
  `((bash
     ((parent-is "program") column-0 0)
     ((node-is ")") parent-bol 0)
     ((node-is "}") parent-bol 0)
     ((node-is "fi") parent-bol 0)
     ((node-is "done") parent-bol 0)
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
     ((parent-is "do_group") parent-bol sh-basic-offset)
     ((parent-is "if_statement") parent-bol sh-basic-offset)
     ((parent-is "elif_clause") parent-bol sh-basic-offset)
     ((parent-is "else_clause") parent-bol sh-basic-offset)
     ((parent-is "case_statement") parent-bol sh-basic-offset)
     ((parent-is "case_item") parent-bol sh-basic-offset)
     ((parent-is "array") parent-bol sh-basic-offset)
     ((parent-is "ERROR") prev-line 0)
     (no-node parent-bol sh-basic-offset))))

;;;###autoload
(defun sh-ts-indent-setup ()
  "Configure tree-sitter indentation in `bash-ts-mode' or bash/sh `sh-mode'."
  (when (and (or (derived-mode-p 'bash-ts-mode)
                 (and (derived-mode-p 'sh-mode)
                      (memq sh-shell '(bash sh))))
             (treesit-ready-p 'bash t))
    (unless (treesit-parser-list nil 'bash)
      (treesit-parser-create 'bash))
    (setq-local treesit-simple-indent-rules (sh-ts-indent--rules))
    (setq-local indent-line-function #'treesit-indent)
    (setq-local indent-region-function #'treesit-indent-region)))

;;;###autoload
(defun sh-ts-indent-enable ()
  "Enable tree-sitter indentation for `bash-ts-mode' and bash/sh `sh-mode'."
  (interactive)
  (add-hook 'bash-ts-mode-hook #'sh-ts-indent-setup)
  (add-hook 'sh-mode-hook #'sh-ts-indent-setup)
  (add-hook 'sh-set-shell-hook #'sh-ts-indent-setup))

;;;###autoload
(defun sh-ts-indent-disable ()
  "Disable tree-sitter indentation for `bash-ts-mode' and `sh-mode'."
  (interactive)
  (remove-hook 'bash-ts-mode-hook #'sh-ts-indent-setup)
  (remove-hook 'sh-mode-hook #'sh-ts-indent-setup)
  (remove-hook 'sh-set-shell-hook #'sh-ts-indent-setup))

(sh-ts-indent-enable)

(provide 'sh-ts-indent)
;;; sh-ts-indent.el ends here
