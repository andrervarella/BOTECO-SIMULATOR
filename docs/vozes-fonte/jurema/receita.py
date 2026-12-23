import subprocess
CL="silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
P="aresample=48000,rubberband=pitch=1.05:tempo=%s:formant=shifted:pitchq=quality,highpass=f=110,equalizer=f=3000:t=q:w=1:g=1.5,volume=2dB,asoftclip=type=tanh:threshold=0.9,loudnorm=I=-19:TP=-1.5:LRA=11"
for k,s,cut,t in (('grito','ng_b','atrim=0:2.80,asetpts=PTS-STARTPTS,',1.07),('radio','ng_b','atrim=3.36:6.2,asetpts=PTS-STARTPTS,',1.12),('vl_jurema','nf_a','',1.16)):
    subprocess.run(['ffmpeg','-v','error','-y','-i',f'takes2/v10/{s}.mp3','-af',cut+CL+P%t,'-ac','1','-ar','24000','-c:a','libvorbis','-q:a','5',f'jur2/{k}.ogg'],check=True)
