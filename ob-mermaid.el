;;; ob-mermaid.el --- org-babel support for mermaid evaluation  -*- lexical-binding: t; -*-

;; Copyright (C) 2018 Alexei Nunez

;; Author: Alexei Nunez <alexeirnunez@gmail.com>
;; URL: https://github.com/arnm/ob-mermaid
;; Keywords: lisp
;; Version: 0

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <http://www.gnu.org/licenses/>.

;;; Commentary:

;; Org-Babel support for evaluating mermaid diagrams.
;;
;; Supported header arguments:
;; :file - Output file (required)
;; :format - Output format: svg (default) or ascii
;; :charset - Character set for ascii output (unicode or ascii)
;; :color - Terminal color for ascii output (never, auto or always)
;; :width - Width for ascii output (N or auto)
;; :cmdline - Additional command line arguments

;;; Requirements:

;; mermaid CLI v13+ | https://github.com/mermaid-js/mermaid

;;; Code:
(require 'ob)
(require 'ob-eval)

(defvar org-babel-default-header-args:mermaid
  '((:results . "file") (:exports . "results"))
  "Default arguments for evaluatiing a mermaid source block.")

(defcustom ob-mermaid-cli-path nil
  "Path to the mermaid CLI executable."
  :group 'org-babel
  :type 'string)

(defun ob-mermaid--executable ()
  (or ob-mermaid-cli-path
      (let ((path (executable-find "mermaid")))
        (if path
            (if (file-executable-p path)
                path
              (error "Found mermaid at %s but it's not executable" path))
          (error "`ob-mermaid-cli-path' is not set and mermaid is not in `exec-path'")))))

(defun org-babel-execute:mermaid (body params)
  (let* ((out-file (or (cdr (assoc :file params))
                       (error "mermaid requires a \":file\" header argument")))
         (output-format (or (cdr (assoc :format params)) "svg"))
         (charset (cdr (assoc :charset params)))
         (color (cdr (assoc :color params)))
         (width (cdr (assoc :width params)))
         (cmdline (cdr (assoc :cmdline params)))
         (mermaid (ob-mermaid--executable)))
    (unless (member output-format '("svg" "ascii"))
      (error "mermaid :format must be \"svg\" or \"ascii\", got %s" output-format))
    (let* ((cmd (concat (shell-quote-argument mermaid)
                        " render - --format " output-format
                        (when charset
                          (concat " --charset " charset))
                        (when color
                          (concat " --color " color))
                        (when width
                          (concat " --width " (if (numberp width)
                                                  (number-to-string width)
                                                width)))
                        (when cmdline
                          (concat " " cmdline))
                        " > " (org-babel-process-file-name out-file))))
      (message "%s" cmd)
      (org-babel-eval cmd body)
      nil)))

(provide 'ob-mermaid)

;;; ob-mermaid.el ends here
