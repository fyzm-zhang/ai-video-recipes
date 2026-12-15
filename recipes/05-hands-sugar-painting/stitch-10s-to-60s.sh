#!/bin/bash
# 菜谱 05：非遗的手·糖画 — 6 段 10 秒拼 60 秒
# 用法：把 clip1.mp4 ~ clip6.mp4 放到同一目录，运行 ./stitch-10s-to-60s.sh
# 要求：系统 FFmpeg 8.1.2 已验证可用
set -e
cd "$(dirname "$0")"

for i in 1 2 3 4 5 6; do
  if [ ! -f "clip${i}.mp4" ]; then echo "缺 clip${i}.mp4"; exit 1; fi
  ffprobe -v error -show_entries format=duration -of csv=p=0 "clip${i}.mp4"
done

cat > concat.txt << 'EOF'
file 'clip1.mp4'
file 'clip2.mp4'
file 'clip3.mp4'
file 'clip4.mp4'
file 'clip5.mp4'
file 'clip6.mp4'
EOF

ffmpeg -y -f concat -safe 0 -i concat.txt -vf "scale=1280:720,fps=24" -c:v libx264 -crf 18 -c:a aac -b:a 128k sugar-painting-60s.mp4

echo "完成：sugar-painting-60s.mp4"
ffprobe -v error -show_entries format=duration -show_entries stream=width,height -of default=noprint_wrappers=1 sugar-painting-60s.mp4
