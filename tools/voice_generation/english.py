"""Direct Piper ONNX inference with CMU pronunciations and local names."""
from pathlib import Path
import importlib.util
import re,json
import numpy as np
import onnxruntime as ort

special={
"breakfast's":"bɹˈɛkfəsts","footbridge":"fˈʊtbɹɪdʒ","meter's":"mˈiːtɚz","pocket's":"pˈɑːkɪts","roadworks":"ɹˈoʊdwɜːɹks","tea's":"tˈiːz",
"thane":"tˈɑːneɪ","airoli":"aɪɹˈoʊli","ghansoli":"ɡən sˈoʊli","kopar":"kˈoʊpəɹ",
"khairane":"kɛɹˈɑːneɪ","ghatkopar":"ɡɑːt kˈoʊpəɹ","vashi":"vˈɑːʃi",
"kurla":"kˈʊɹlə","dadar":"dˈɑːdəɹ","andheri":"əndˈɛɹi","csmt":"sˌiː ɛs ɛm tˈiː",
"vada":"vˈɑːdə","vadas":"vˈɑːdəz","chai":"tʃˈaɪ","bhel":"bˈeɪl","mumbai":"mʊmbˈaɪ",
"mum":"mˈʌm","mum's":"mˈʌmz","pav":"pˈɑːv","thirty":"θˈɜːɹti","chutney":"tʃˈʌtni",
"auto":"ˈɔːtoʊ","rickshaw":"ɹˈɪkʃɔː","rupee":"ɹuːpˈiː","jingling":"dʒˈɪŋɡlɪŋ"}
ipa=dict(zip("AA AE AH AO AW AY CH DH EH ER EY G HH IH IY JH NG OW OY R SH TH UH UW Y ZH".split(),
             "ɑː æ ʌ ɔː aʊ aɪ tʃ ð ɛ ɜːɹ eɪ ɡ h ɪ iː dʒ ŋ oʊ ɔɪ ɹ ʃ θ ʊ uː j ʒ".split()))
def phone(x):
    if x=="AH0": return "ə"
    if x=="ER0": return "ɚ"
    key=x.rstrip("012")
    return {"1":"ˈ","2":"ˌ"}.get(x[-1],"")+ipa.get(key,key.lower())

class English:
    def __init__(self,path):
        opt=ort.SessionOptions()
        opt.intra_op_num_threads=2
        model=path/"en_US-libritts_r-medium.onnx"
        self.model=ort.InferenceSession(str(model),opt,providers=["CPUExecutionProvider"])
        self.ids=json.loads(model.with_suffix(".onnx.json").read_text("utf8"))["phoneme_id_map"]
        self.words=special.copy()
        lex=Path(importlib.util.find_spec("cmudict").origin).parent/"data/cmudict.dict"
        for l in lex.read_text("utf8").splitlines():
            word,phones=l.split(" ",1)
            if word not in self.words:
                self.words[word]="".join(phone(x) for x in phones.split("#")[0].split())

    def say(self,text,sid,speed):
        words=re.findall("[a-z']+|[,.!?]",text.lower())
        phonemes=""
        for w in words:
            if w in ",.?!": phonemes+=w
            else:
                if w not in self.words: print("Spelling fallback",w,flush=True)
                phonemes+=" "+self.words.get(w,w)
        seq=self.ids["^"].copy()
        for c in phonemes.strip():
            if c in self.ids:
                seq.extend(self.ids[c])
                seq.extend(self.ids["_"])
        seq.extend(self.ids["$"])
        inputs={"input":np.array([seq],np.int64),"input_lengths":np.array([len(seq)],np.int64),
                "sid":np.array([sid],np.int64),"scales":np.array([.59,1./speed,.6],np.float32)}
        return self.model.run(None,inputs)[0].flatten(),22050
