# Preview the Dell monitor webcam (mirrored, like a mirror)
if command -v ffplay >/dev/null 2>&1; then
    alias webcam='ffplay -hide_banner -loglevel error -f v4l2 -input_format mjpeg -video_size 1920x1080 -framerate 30 -an -vf hflip /dev/v4l/by-id/usb-CNFDF25F301030004060_Integrated_Webcam_FHD_0x0001-video-index0'
fi
