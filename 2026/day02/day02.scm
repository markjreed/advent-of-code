(define (main filename)
  (let ((programs (file->lines filename)))
       (for-each process programs)))

(define (process program)
  (let* ((len (string-length program))
         (label (if (<= len 10)
                    (if (>= len 8) program (string-append program "\t"))
                    (string-append (substring program 0 7) "..."))))
        (display label)
        ; part 1
        (display "\tas-is: ")
        (display (run program))
        ; part 2
        (display "\tmaximized: ")
        (display (maximize-distance program))
        (newline)))

(define (color-to-position color)
  (string-find-next-char "roygbv" color))

(define (color-to-distance current color)
  (let ((curmod6 (remainder current 6))
        (pos (color-to-position color)))
       (+ (- pos curmod6) (if (> pos curmod6) 0 6))))

(define (run program)
  (let ((current 0))
       (string-for-each (lambda (color)
                                (set! current (+ current (color-to-distance current color)))) program)
       current))

(define (maximize-distance program)
  (maximize-distance-helper 0 (string->list program)))

(define (maximize-distance-helper current options)
  (if (null? options)
      current
      (let* ((sorted (sort-by-distance current options))
             (best (car sorted))
             (rest (cdr sorted)))
            (maximize-distance-helper (+ current (color-to-distance current best)) rest))))

(define (sort-by-distance current options)
  (map (lambda (pair) (cadr pair))
       (sort (map (lambda (color) (list (color-to-distance current color) color)) options)
             (lambda (a b) (> (car a) (car b))))))

(define (script-args)
  (let* ((argv (command-line))
         (rest (find (lambda (l) (not (null? l))) (list (member "--args" argv) (member "--" argv)))))
        (if rest (cdr rest) '())))

(define (file->lines filename)
  (call-with-input-file filename
                        (lambda (port)
                                (let loop ((line (read-line port))
                                           (acc '()))
                                     (if (eof-object? line)
                                         (reverse acc)
                                         (loop (read-line port) (cons line acc)))))))

(define (die msg . irritants)
  (let ((port (notification-output-port)))
       (newline port)
       (display msg port)
       (for-each (lambda (x)
                         (display " " port)
                         (write x port))
                 irritants)
       (newline port)
       (flush-output-port port))
  (%exit 1))

(define (writeln . args)
  (apply display args)
  (newline))

(let ((argv0 (car (cdr (member "--load" (command-line)))))
      (args (script-args)))
     (if (not (null? args ))
         (main (car args))
         (die (string-append "Usage: " argv0 " filename"))))
