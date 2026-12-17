# Figures of the example: python3 figures.py  (numpy, pandas, matplotlib, statsmodels)
# Data: Engel (1857), as distributed with statsmodels and with the R package quantreg
import os, sys, glob, warnings
import numpy as np, matplotlib as mpl, matplotlib.pyplot as plt, statsmodels.api as sm, statsmodels.formula.api as smf
from matplotlib import font_manager as fm
for f in glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','_extensions','**','*.ttf'),recursive=True): fm.fontManager.addfont(f)
mpl.rcParams.update({'font.family':'ETBembo','font.size':18,'axes.spines.top':False,'axes.spines.right':False,'axes.linewidth':.8,
 'axes.edgecolor':'#444','xtick.color':'#444','ytick.color':'#444','text.color':'#222','axes.labelcolor':'#222','svg.fonttype':'path','xtick.major.width':.8,'ytick.major.width':.8,'axes.unicode_minus':False})
L=sys.argv[1] if len(sys.argv)>1 else 'en'; IT=L=='it'; OUT=f'figures/{L}'; os.makedirs(OUT,exist_ok=True)
def tr(it,en): return it if IT else en
RED='#a00000'; G='#6b6b64'
warnings.filterwarnings("ignore")
d=sm.datasets.engel.load_pandas().data
taus=[.05,.25,.5,.75,.95]
fit={t:smf.quantreg('foodexp~income',d).fit(q=t) for t in taus}
ols=smf.ols('foodexp~income',d).fit()
for t in taus: print(t,fit[t].params.round(3).to_dict(), fit[t].bse.round(3).to_dict())
print('ols',ols.params.round(3).to_dict(),(d.income>3000).sum(), len(d))
px=1/72
def fig(w,h): 
    f=plt.figure(figsize=(w*px,h*px)); f.patch.set_alpha(0); return f
def fmt(v,_=None): return f'{round(v):,}'.replace(',',tr('.',','))
def dec(v,n): return f'{v:.{n}f}'.replace('.',tr(',','.'))
def base(f,rect):
    a=f.add_axes(rect); a.patch.set_alpha(0)
    a.scatter(d.income,d.foodexp,s=13,c='#555',alpha=.55,lw=0); a.set_xlim(300,3000); a.set_ylim(150,2100)
    a.spines['bottom'].set_bounds(d.income.min(),d.income[d.income<3000].max()); a.spines['left'].set_bounds(d.foodexp.min(),d.foodexp.max())
    a.set_xticks([500,1000,1500,2000,2500]); a.set_yticks([500,1000,1500,2000]); a.xaxis.set_major_formatter(fmt); a.yaxis.set_major_formatter(fmt)
    a.set_xlabel(tr('Reddito annuo (franchi belgi)','Annual income (Belgian francs)')); a.text(0,1.0,tr('Spesa per il cibo (franchi belgi)','Spending on food (Belgian francs)'),transform=a.transAxes,va='bottom',ha='left'); return a
f=fig(760,470); base(f,[.075,.13,.9,.8]); f.savefig(f'{OUT}/scatter.svg'); plt.close()
f=fig(760,470); a=base(f,[.075,.13,.78,.8]); a.collections[0].set_alpha(.25)
x=np.array([400,2850])
for t in taus:
    b=fit[t].params; y=b.iloc[0]+b.iloc[1]*x; xe=x.copy().astype(float)
    if y[1]>2050: xe[1]=(2050-b.iloc[0])/b.iloc[1]; y=b.iloc[0]+b.iloc[1]*xe
    a.plot(xe,y,c='#222',lw=1.8 if t==.5 else .9); a.text(xe[1]+30,y[1],(tr('mediana','median') if t==.5 else tr(f'{round(t*100)}° percentile',f'{round(t*100)}th percentile')),va='center',fontsize=16,clip_on=False)
y=ols.params.iloc[0]+ols.params.iloc[1]*x; a.plot(x,y,c=RED,lw=1.8); a.text(x[1]+30,y[1]+14,tr('media','mean'),c=RED,va='center',fontsize=16,clip_on=False)
f.savefig(f'{OUT}/lines.svg'); plt.close()
# slopes: estimates and bootstrap intervals (families are resampled)
T=np.arange(.05,.951,.05); rng=np.random.default_rng(1857); B=1000
X=sm.add_constant(d.income).to_numpy(); Y=d.foodexp.to_numpy(); n=len(Y)
S=np.array([sm.QuantReg(Y,X).fit(q=t).params[1] for t in T]); boot=np.empty((B,len(T))); bols=np.empty(B)
for b in range(B):
    i=rng.integers(0,n,n); bols[b]=np.linalg.lstsq(X[i],Y[i],rcond=None)[0][1]
    boot[b]=[sm.QuantReg(Y[i],X[i]).fit(q=t,max_iter=3000).params[1] for t in T]
LO,U=np.quantile(boot,[.025,.975],axis=0)
for k in (0,4,9,14,18): print(round(T[k],2),'slope',round(S[k],3),'bootstrap se',round(boot[:,k].std(ddof=1),3))
print('least squares, bootstrap se',round(bols.std(ddof=1),3), 'band',LO.min().round(3),U.max().round(3))
f=fig(760,440); a=f.add_axes([.075,.14,.9,.77]); a.patch.set_alpha(0)
a.fill_between(T,LO,U,color='#ddd9c8',lw=0); a.plot(T,S,c='#222',lw=1.5); a.plot(T,S,'o',c='#222',ms=4)
m=ols.params.iloc[1]; a.axhline(m,c=RED,lw=1.2); a.text(.052,m+.008,tr('minimi quadrati','least squares'),c=RED,fontsize=16)
for i,dy,ha in((0,-.035,'left'),(9,.02,'right'),(18,-.04,'right')): a.text(T[i],S[i]+dy,dec(S[i],2),ha=ha,fontsize=17)
a.set_xticks([.05,.25,.5,.75,.95]); a.xaxis.set_major_formatter(lambda v,_:dec(v,2)); a.yaxis.set_major_formatter(lambda v,_:dec(v,1))
a.set_xlim(.03,.97); a.set_ylim(.27,.78); a.set_yticks([.3,.4,.5,.6,.7]); a.spines['bottom'].set_bounds(.05,.95); a.spines['left'].set_bounds(.3,.7)
a.set_xlabel('Quantile'); a.text(0,1.0,tr('Pendenza: spesa per il cibo in più per ogni franco di reddito','Slope: extra spending on food for each extra franc of income'),transform=a.transAxes,va='bottom'); f.savefig(f'{OUT}/slopes.svg'); plt.close()
# small multiples
import pandas as pd
d['g']=pd.qcut(d.income,5,labels=False); f=fig(1140,400); bins=np.arange(200,2101,50)
for g in range(5):
    a=f.add_axes([.01+g*.198,.15,.18,.66]); a.patch.set_alpha(0); v=d.foodexp[d.g==g]; inc=d.income[d.g==g]
    a.hist(v,bins=bins,color='#8a8a80',rwidth=.85); a.set_ylim(0,23); a.set_xlim(200,2100); a.set_yticks([]); a.spines['left'].set_visible(False)
    a.axvline(v.median(),ymax=.93,c=RED,lw=1.3); a.text(v.median()+25,21.4,fmt(round(v.median())),c=RED,fontsize=17,va='center')
    a.set_xticks([500,1000,1500,2000]); a.xaxis.set_major_formatter(fmt); a.tick_params(labelsize=15)
    a.set_title(f'{fmt(inc.min())}–{fmt(inc.max())}',loc='left',fontsize=19,pad=12)
    print(g,round(v.median()),round(v.quantile(.75)-v.quantile(.25)),len(v))
f.savefig(f'{OUT}/multiples.svg'); plt.close()
f=fig(335,190); a=f.add_axes([.03,.16,.94,.8]); a.patch.set_alpha(0); u=np.linspace(-1,1,201)
for t,c,lx,ha in((.5,'#222',-1,'left'),(.9,RED,.98,'right')): a.plot(u,u*(t-(u<0)),c=c,lw=1.6)
a.text(-.98,.58,tr('mediana','median'),fontsize=17); a.text(.62,.82,tr('90° percentile','90th percentile'),c=RED,fontsize=17,ha='right'); a.set_yticks([]); a.spines['left'].set_visible(False); a.set_xticks([0]); a.set_xlabel(tr('errore','error'),labelpad=-14,x=.85); a.set_ylim(0,1)
f.savefig(f'{OUT}/loss.svg'); plt.close()
