from pathlib import Path
import imageio_ffmpeg as f
import subprocess as sp
start,end=[int(i)/24 for i in Path('.local/cut.txt').read_text().split()]
filters=[]
if end-start>2:
 filters=['-vf',f"select='not(between(t,{start},{end}))',setpts=N/24/TB",'-af',f"aselect='not(between(t,{start},{end}))',asetpts=N/SR/TB"]
sp.run([f.get_ffmpeg_exe(),'-loglevel','error','-y','-i','.local/reel.avi',*filters,'-c:v','libx264','-threads','2','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart','-c:a','aac','art/previews/PawHarbor.mp4'],check=True)
