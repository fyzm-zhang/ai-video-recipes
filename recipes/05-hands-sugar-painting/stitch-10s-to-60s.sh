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

# 注意：不要用 concat demuxer 直拼，生成片段的音轨时间戳会把成片时长拉长一倍（实测约 118 秒）；用 filter concat 重编码。
ffmpeg -y -i clip1.mp4 -i clip2.mp4 -i clip3.mp4 -i clip4.mp4 -i clip5.mp4 -i clip6.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a][3:v][3:a][4:v][4:a][5:v][5:a]concat=n=6:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -pix_fmt yuv420p -r 24 -c:a aac -b:a 128k sugar-painting-60s.mp4

echo "完成：sugar-painting-60s.mp4"
ffprobe -v error -show_entries format=duration -show_entries stream=width,height -of default=noprint_wrappers=1 sugar-painting-60s.mp4
