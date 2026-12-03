(define (main filename)
  (let ((programs (file->lines filename)))
       (for-each process programs)))

(define +color-sequence+ "roygbv")
(define +color-distance+ 
        (string-append (substring +color-sequence+ 1)
                       (substring +color-sequence+ 0 1)))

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
        (display (maximize-distance program len))
        (newline)))


(define (color-to-position color)
  (string-find-next-char +color-sequence+ color))

(define (color-to-distance current color)
  (let ((curmod6 (remainder current 6))
        (pos (color-to-position color)))
       (+ (- pos curmod6) (if (> pos curmod6) 0 6))))

(define (run program)
  (let ((current 0))
       (string-for-each (lambda (color)
                                (set! current (+ current (color-to-distance current color)))) program)
       current))

(define (maximize-distance program len)
    (let* ((color-counts (count-colors program))
           (first (find (lambda (c) (assoc c color-counts)) (string->list +color-distance+)))
           (loss (if first (- 5 (string-find-next-char +color-distance+ first)) 0)))
      (- (* 6 len) loss)))

(define (count-colors program) 
    (let ((counts (make-vector 256 0))) 
      (for-each (lambda (c) (vector-set! counts c (+ (vector-ref counts c) 1))) 
                (map char->integer (string->list program))) 
      (let loop ((code 255) (acc '()))
        (if (< code 0)
            acc
            (let ((c (vector-ref counts code)))
                (loop (- code 1)
                  (if (> c 0)
                      (cons (cons (integer->char code) c) acc)
                      acc)))))))
            
(define (script-args)
  (let* ((argv (command-line))
         (args (member "--args" argv))
         (flags (if args (member "--" args) ())))
         (if flags (cdr flags) ())))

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
