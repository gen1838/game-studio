"""gathers what hidden.py (skull), hiddenbody.py (clothes) and hiddenhair.py (hair) found into unseen.pkl, which thin.py uses. Only needed again when the form changes"""
import pickle,numpy as np
h=np.load('hidden.npy');h=np.nonzero(h)[0] if h.dtype==bool else h
d={(k,0):v for k,v in pickle.load(open('hiddenbody.pkl','rb')).items() if len(v)};d['skull',0]=h;d.update(pickle.load(open('hiddenhair.pkl','rb')));pickle.dump(d,open('unseen.pkl','wb'))
