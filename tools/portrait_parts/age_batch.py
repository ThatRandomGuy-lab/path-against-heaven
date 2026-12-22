# Writes the paint jobs for the older looks (DESIGN/26). Usage: age_batch.py <batch name> <cap> <g_face_stage>...
import json, re, sys
SRC={'m_calm':'KIT-m-tied-c','m_rough':'KITP-m-rugged-2','m_sharp':'KIT2-m-sharp-2','m_gentle':'KIT2-m-gentle','f_calm':'KIT-f-tied-1','f_proud':'KITP-f-sharp','f_gentle':'KIT2-f-gentle','f_plain':'KIT2-f-plain'}
J={j['id']:j for b in ('batch10a_people_kit','batch11a_people_kit2') for j in json.load(open(f'art/batches/{b}.json'))['jobs']}
AGE={'mature':(.40,'(42 years old, mature adult face:1.2), faint lines beside the mouth, faint lines under the eyes'),
 'middle':(.44,'(58 years old, middle-aged, older face:1.25), lines beside the mouth, crow\'s feet, lines on the forehead, slightly hollow cheeks'),
 'old':(.50,'(75 years old, elderly, old face:1.3), wrinkled face, crow\'s feet, sunken cheeks, deep lines beside the mouth, forehead lines, thin grey eyebrows')}
YOUTH={'m_sharp':('KIT2-m-youth-stern','lean angular face','lean face, narrow eyes, high cheekbones, thin slanted eyebrows','serious determined expression','cool calm expression'),
 'm_gentle':('KIT2-m-youth-calm','soft jawline','round friendly face, soft wide nose','calm honest expression','friendly faint smile'),
 'f_gentle':('KIT2-f-youth-calm','PLACE','round friendly face, soft curved eyebrows','PLACE',''),'f_plain':('KIT2-f-youth-proud','lean oval face, sharp straight black eyebrows','plain tanned face, broad cheekbones, freckles, thick straight black eyebrows','serious proud expression','steady honest expression')}
DROP='wrinkles|old|eye bags|lines around mouth|forehead lines|tired|middle-aged|frown|makeup'
def job(key,i,seed=0,strength=None):
    g,n,st=key.split('_')
    if st=='youth':   # plain and clothed, the wording of the approved youth faces (DESIGN/25)
        src,a,b,c,d=YOUTH[g+'_'+n]; s=J[src]; p=s['prompt']
        if a=='PLACE': p=re.sub(r'oval face|soft oval face',b,p,count=1)
        else: assert a in p and c in p,key; p=p.replace(a,b).replace(c,d)
        return dict(id=f'AGE-{g}-{n}-youth'+(f'-{seed}' if seed else ''),size='portrait',quantity=1,seed=106500+7*i+101*seed,recipe='manhua',init_image=f'art/raw/guides/age_{key}.png',strength=strength or .46,prompt=p,mature=False,neg_extra=s['neg_extra'])
    s=J[SRC[g+'_'+n]]; k,age=AGE[st]; p=s['prompt'].replace('smooth clear skin, ','').replace('handsome ','').replace('beautiful ','').replace('middle-aged man, ','').replace('long eyelashes, ','')
    p,c=re.subn(r'\d\d years old',age.replace('\\',''),p,count=1); assert c==1,key
    if st=='old': p=re.sub(r'(straight thick|thin slanted|soft thick|thick straight|soft curved|arched|soft|straight) black eyebrows','thin grey eyebrows',p).replace('dark red lips','muted dark red lips').replace('rose lips','pale lips')
    neg=', '.join(x for x in s['neg_extra'].strip(', ').split(', ') if not re.fullmatch(DROP,x)); neg=', '+neg+', smooth skin, green jewelry'+('' if st=='old' else ', very old, elderly, grey hair')+(', beard, moustache' if g=='m' else ', eyelash extensions')
    return dict(id=f'AGE-{g}-{n}-{st}'+(f'-{seed}' if seed else ''),size='portrait',quantity=1,seed=106000+7*i+101*seed,recipe='manhua',init_image=f'art/raw/guides/age_{key}.png',strength=strength or k,prompt=p,mature=False,neg_extra=neg)
if __name__=='__main__':
    name,cap,keys=sys.argv[1],int(sys.argv[2]),sys.argv[3:]; jobs=[]
    for i,k in enumerate(keys):   # key[:seed[:strength]]
        a=k.split(':'); jobs.append(job(a[0],i,int(a[1]) if len(a)>1 else 0,float(a[2]) if len(a)>2 else None))
    json.dump(dict(batch=name,buzz_cap=cap,jobs=jobs),open(f'art/batches/{name}.json','w'),indent=1)
