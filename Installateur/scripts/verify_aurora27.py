import hashlib, subprocess, sys
def read(name):
    return subprocess.check_output(['7zz','x','-so','-spd',sys.argv[1],name])
version='7.4.0-aurora27'
kernel='vmlinuz-'+version
initrd='initrd.img-'+version
if hashlib.sha256(read(kernel)).hexdigest()!='48469ace67a9eb7ed6f83bb3b56591e6191223edb744d29ade5f4fd7c6a80113':
    raise SystemExit('Aurora 27 kernel missing or different')
cfg=read('grub/grub.cfg')
if not read(initrd) or not all(key.encode() in cfg for key in (kernel,initrd)):
    raise SystemExit('Aurora 27 initrd or GRUB references missing')
print('Aurora 27 kernel, initrd and GRUB references verified')
