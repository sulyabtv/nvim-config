;; extends

; Show images for links with a description.
; orgmode's own query only handles links without descriptions.
(link_desc url: (expr) @image.src
  (#gsub! @image.src "^file:" "")
  (#match? @image.src "(png|jpg|jpeg|gif|bmp|webp|tiff|heic|avif|svg)$"))
