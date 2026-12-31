import re,sys
f='tools/wpgen/wp_data_c.py'; s=open(f).read(); s2=re.sub(r'(completed_in="\d+"), completed_in=None',r'\1',s); print(s!=s2); open(f,'w').write(s2)
