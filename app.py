import streamlit as st
import pandas as pd
import plotly.express as px
from pathlib import Path

st.set_page_config(page_title="Zippto Night Owl",layout="wide")
st.title("Zippto Night Owl | Night vs Day Economics")
st.caption("Analysis uses cleaned, delivered, non-test orders. Timestamps are IST.")
BASE_DIR = Path(__file__).resolve().parent.parent
DATA = BASE_DIR / "data" / "processed" / "cleaned_delivered_orders.csv.gz"
if not DATA.exists():
    st.error("Missing data/processed/cleaned_delivered_orders.csv.gz Run the notebook or analysis pipeline first.")
    st.stop()
df=pd.read_csv(DATA,parse_dates=['created_ist','week_start'])
df=df[df.since_launch.astype(str).str.lower().isin(['true','1'])].copy()
df['hour_band']=df.hour_band.astype(str)
df['experiment_group']=df.customer_id.map(pd.read_csv('data/raw/experiment_assignment.csv').set_index('customer_id').experiment_group)
city_opts=sorted(df.city_clean.dropna().unique())
band_opts=sorted(df.hour_band.dropna().unique())
week_opts=sorted(df.week_start.astype(str).unique())
exp_opts=['All']+sorted(df.experiment_group.dropna().unique())
c1,c2,c3,c4=st.columns(4)
city=c1.multiselect('City',city_opts,default=city_opts)
band=c2.multiselect('Hour band',band_opts,default=band_opts)
week=c3.multiselect('Week',week_opts,default=week_opts)
exp=c4.selectbox('Experiment group',exp_opts)
f=df[df.city_clean.isin(city)&df.hour_band.isin(band)&df.week_start.astype(str).isin(week)]
if exp!='All': f=f[f.experiment_group==exp]
night=f[f.is_night.astype(str).str.lower().isin(['true','1'])]
orders=len(f); gmv=f.gmv.sum(); aov=gmv/orders if orders else 0; cm=f.contribution_margin.sum(); cm_order=cm/orders if orders else 0
repeat=0
nc=night.groupby('customer_id').size()
repeat=100*(nc.ge(2).sum()/len(nc)) if len(nc) else 0
ontime=100*f.on_time.astype(str).str.lower().isin(['true','1']).mean() if orders else 0
k=st.columns(5)
k[0].metric('Delivered orders',f'{orders:,}')
k[1].metric('GMV',f'INR {gmv:,.0f}')
k[2].metric('AOV',f'INR {aov:,.2f}')
k[3].metric('CM / order',f'INR {cm_order:,.2f}')
k[4].metric('On-time',f'{ontime:.1f}%')
st.metric('Night repeat rate',f'{repeat:.1f}%')
left,right=st.columns(2)
with left:
    h=f.groupby('hour',as_index=False).agg(orders=('order_id','count'))
    st.plotly_chart(px.bar(h,x='hour',y='orders',title='Orders by IST hour'),use_container_width=True)
with right:
    city_cm=f.groupby('city_clean',as_index=False).agg(cm=('contribution_margin','sum'),orders=('order_id','count'))
    city_cm['cm_per_order']=city_cm.cm/city_cm.orders
    st.plotly_chart(px.bar(city_cm,x='city_clean',y='cm_per_order',title='Contribution margin per order by city'),use_container_width=True)
left,right=st.columns(2)
with left:
    trend=f.groupby(['week_start','is_night'],as_index=False).agg(orders=('order_id','count'))
    trend['period']=trend.is_night.map({True:'Night',False:'Day'})
    st.plotly_chart(px.line(trend,x='week_start',y='orders',color='period',title='Weekly night vs day orders'),use_container_width=True)
with right:
    perf=f.groupby('hour_band',as_index=False).agg(orders=('order_id','count'),cm=('contribution_margin','sum'))
    perf['cm_per_order']=perf.cm/perf.orders
    st.plotly_chart(px.bar(perf,x='hour_band',y='cm_per_order',title='CM per order by hour band'),use_container_width=True)
st.subheader('Filtered order-level data')
st.dataframe(f[['order_id','customer_id','city_clean','created_ist','hour','hour_band','is_night','gmv','refund_gmv','net_revenue','rider_cost','packaging_cost','night_store_cost_alloc','contribution_margin','on_time','experiment_group']].head(500),use_container_width=True)
st.caption('Note: shared night-store fixed costs are allocated to night orders, including zero-order store-night costs, in the provided contribution_margin field.')
