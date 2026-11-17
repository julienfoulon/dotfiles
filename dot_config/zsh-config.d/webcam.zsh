# Preview the webcams (mirrored, like a mirror)
if command -v ffplay >/dev/null 2>&1; then
    alias webcam='ffplay -hide_banner -loglevel error -f v4l2 -input_format mjpeg -video_size 1920x1080 -framerate 30 -an -vf hflip /dev/v4l/by-id/usb-CNFDF25F301030004060_Integrated_Webcam_FHD_0x0001-video-index0'
fi
# Laptop IPU6 camera through PipeWire, so it gets the same settings as browsers
if command -v gst-launch-1.0 >/dev/null 2>&1; then
    alias webcam-laptop='gst-launch-1.0 -q pipewiresrc target-object=libcamera_input.__SB_.PC00.LNK1 ! videoconvert ! videoflip method=horizontal-flip ! autovideosink'
fi
