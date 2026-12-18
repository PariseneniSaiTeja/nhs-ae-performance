"""
within_trust_12hr_vs_4hr.py
Follow-up test suggested on LinkedIn: compare each major A&E (Type 1) trust with itself,
same month one year apart. When 12-hour waits per 100 A&E emergency admissions fall,
does that trust's 4-hour performance improve?
Pairs where admissions changed by more than 30% are excluded (mergers, service changes).
Run from the project folder:  python scripts/within_trust_12hr_vs_4hr.py
"""
from pathlib import Path
import pandas as pd, numpy as np
ROOT=Path(__file__).resolve().parent.parent
D=str(ROOT/'powerbi'/'data')+'/'

f=pd.read_csv(D+'fact_ae_monthly.csv').merge(pd.read_csv(D+'dim_trust.csv'),on='trust_key')
t=f[f.provider_type=='Type 1'].copy()
t['pct4']=100*(1-t.total_over4/t.total_att)
t['pct4_t1']=100*(1-t.type1_over4/t.type1_att)
t['r12']=100*t.dta_12plus_hrs/t.adm_via_ae
t['d']=pd.to_datetime(t.month_key.astype(str),format='%Y%m')
prev=t[['org_code','d','pct4','pct4_t1','r12','adm_via_ae']].copy(); prev['d']=prev.d+pd.DateOffset(years=1)
p=t.merge(prev,on=['org_code','d'],suffixes=('','_ly'))
n0=len(p)
p=p[(p.adm_via_ae>=200)&(p.adm_via_ae_ly>=200)]
n1=len(p)
chg=p.adm_via_ae/p.adm_via_ae_ly-1
p=p[chg.abs()<=0.30]  # drops merger-affected pairs (RAL, RA7) and other structural breaks
n2=len(p)
print('pairs',n0,'after min volume',n1,'after merger/structural guard',n2,'trusts',p.org_code.nunique())
p['dr12']=p.r12-p.r12_ly; p['dpct4']=p.pct4-p.pct4_ly; p['dpct4_t1']=p.pct4_t1-p.pct4_t1_ly
# 1) pooled correlation of YoY changes
print('corr d12 vs d4 (all types):',round(p.dr12.corr(p.dpct4),3),' Type1 only:',round(p.dr12.corr(p.dpct4_t1),3))
print('spearman:',round(p.dr12.corr(p.dpct4,method='spearman'),3))
# 2) groups
p['grp']=np.select([p.dr12<=-2,p.dr12>=2],['fell 2+','rose 2+'],'roughly same')
g=p.groupby('grp').agg(pairs=('dpct4','size'),avg_d12=('dr12','mean'),avg_d4=('dpct4','mean'),share_4hr_up=('dpct4',lambda s:(s>0).mean()*100))
print(g.round(2).to_string())
# slope: pp change in 4hr per 1-point fall in 12h rate
b=np.polyfit(p.dr12,p.dpct4,1); print('slope pp 4hr per +1 12h-rate:',round(b[0],3))
# 3) per-trust: correlation within each trust across its pairs
pt=p.groupby('org_code').filter(lambda x:len(x)>=12).groupby('org_code').apply(lambda x:x.dr12.corr(x.dpct4))
print('trusts with >=12 pairs:',len(pt),' negative corr:',(pt<0).sum(),' median corr:',round(pt.median(),3))
# 4) trust-level: change over the whole period (avg of pairs)
tl=p.groupby('org_code').agg(dr12=('dr12','mean'),dpct4=('dpct4','mean'),n=('dr12','size'))
tl=tl[tl.n>=12]
print('trust-level corr:',round(tl.dr12.corr(tl.dpct4),3))
q=pd.qcut(tl.dr12,4,labels=['Q1 biggest fall','Q2','Q3','Q4 biggest rise'])
print(tl.groupby(q).agg(trusts=('n','size'),avg_d12=('dr12','mean'),avg_d4=('dpct4','mean')).round(2).to_string())
# robustness: separate years
for yr,s in p.groupby(p.d.dt.year): print(yr,'corr',round(s.dr12.corr(s.dpct4),3),len(s))
out=ROOT/'docs'; out.mkdir(exist_ok=True)
p.to_csv(out/'within_trust_yoy_pairs.csv',index=False); tl.to_csv(out/'within_trust_trust_level.csv')
