(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.l2(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.c(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.fQ(b)
return new s(c,this)}:function(){if(s===null)s=A.fQ(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.fQ(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
fV(a,b,c,d){return{i:a,p:b,e:c,x:d}},
f6(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.fT==null){A.kT()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.a(A.hq("Return interceptor for "+A.l(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.eI
if(o==null)o=$.eI=A.f5(n)
p=q[o]}if(p!=null)return p
p=A.kX(a)
if(p!=null)return p
if(typeof a=="function")return B.H
s=Object.getPrototypeOf(a)
if(s==null)return B.t
if(s===Object.prototype)return B.t
if(typeof q=="function"){o=$.eI
if(o==null)o=$.eI=A.f5(n)
Object.defineProperty(q,o,{value:B.p,enumerable:false,writable:true,configurable:true})
return B.p}return B.p},
fy(a,b){if(a<0||a>4294967295)throw A.a(A.Q(a,0,4294967295,"length",null))
return J.iW(new Array(a),b)},
fz(a,b){if(a<0)throw A.a(A.L("Length must be a non-negative integer: "+a,null))
return A.c(new Array(a),b.h("h<0>"))},
iW(a,b){var s=A.c(a,b.h("h<0>"))
s.$flags=1
return s},
iX(a,b){return J.ix(a,b)},
hb(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
j_(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.hb(r))break;++b}return b},
j0(a,b){var s,r
for(;b>0;b=s){s=b-1
r=a.charCodeAt(s)
if(r!==32&&r!==13&&!J.hb(r))break}return b},
aX(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.bH.prototype
return J.cO.prototype}if(typeof a=="string")return J.aJ.prototype
if(a==null)return J.bI.prototype
if(typeof a=="boolean")return J.cN.prototype
if(Array.isArray(a))return J.h.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ab.prototype
if(typeof a=="symbol")return J.aL.prototype
if(typeof a=="bigint")return J.aK.prototype
return a}if(a instanceof A.f)return a
return J.f6(a)},
R(a){if(typeof a=="string")return J.aJ.prototype
if(a==null)return a
if(Array.isArray(a))return J.h.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ab.prototype
if(typeof a=="symbol")return J.aL.prototype
if(typeof a=="bigint")return J.aK.prototype
return a}if(a instanceof A.f)return a
return J.f6(a)},
a_(a){if(a==null)return a
if(Array.isArray(a))return J.h.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ab.prototype
if(typeof a=="symbol")return J.aL.prototype
if(typeof a=="bigint")return J.aK.prototype
return a}if(a instanceof A.f)return a
return J.f6(a)},
kO(a){if(typeof a=="number")return J.b5.prototype
if(typeof a=="string")return J.aJ.prototype
if(a==null)return a
if(!(a instanceof A.f))return J.bj.prototype
return a},
f4(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.ab.prototype
if(typeof a=="symbol")return J.aL.prototype
if(typeof a=="bigint")return J.aK.prototype
return a}if(a instanceof A.f)return a
return J.f6(a)},
bq(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.aX(a).M(a,b)},
aZ(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.i1(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.R(a).j(a,b)},
it(a,b,c){if(typeof b==="number")if((Array.isArray(a)||A.i1(a,a[v.dispatchPropertyName]))&&!(a.$flags&2)&&b>>>0===b&&b<a.length)return a[b]=c
return J.a_(a).p(a,b,c)},
h_(a,b){return J.a_(a).v(a,b)},
iu(a,b,c){return J.f4(a).ca(a,b,c)},
iv(a,b,c){return J.f4(a).cb(a,b,c)},
l6(a,b,c){return J.f4(a).cc(a,b,c)},
iw(a,b,c){return J.f4(a).cd(a,b,c)},
ix(a,b){return J.kO(a).S(a,b)},
h0(a,b){return J.a_(a).I(a,b)},
iy(a,b,c){return J.a_(a).al(a,b,c)},
iz(a){return J.a_(a).gD(a)},
dv(a){return J.aX(a).gt(a)},
iA(a){return J.R(a).gF(a)},
W(a){return J.a_(a).gn(a)},
aD(a){return J.R(a).gk(a)},
h1(a){return J.aX(a).gu(a)},
iB(a,b){return J.R(a).sk(a,b)},
iC(a,b,c,d){return J.a_(a).G(a,b,c,d)},
iD(a,b,c,d,e){return J.a_(a).J(a,b,c,d,e)},
fr(a,b){return J.a_(a).K(a,b)},
iE(a,b,c){return J.a_(a).by(a,b,c)},
l7(a,b){return J.a_(a).cz(a,b)},
aE(a){return J.aX(a).i(a)},
p:function p(){},
cN:function cN(){},
bI:function bI(){},
bJ:function bJ(){},
ar:function ar(){},
cZ:function cZ(){},
bj:function bj(){},
ab:function ab(){},
aK:function aK(){},
aL:function aL(){},
h:function h(a){this.$ti=a},
cM:function cM(){},
dT:function dT(a){this.$ti=a},
cu:function cu(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
b5:function b5(){},
bH:function bH(){},
cO:function cO(){},
aJ:function aJ(){}},A={fA:function fA(){},
h6(a,b,c){if(t.O.b(a))return new A.cb(a,b.h("@<0>").P(c).h("cb<1,2>"))
return new A.aF(a,b.h("@<0>").P(c).h("aF<1,2>"))},
hc(a){return new A.bL("Field '"+a+"' has been assigned during initialization.")},
j2(a){return new A.bL("Field '"+a+"' has not been initialized.")},
dr(a,b,c){return a},
fU(a){var s,r
for(s=$.aV.length,r=0;r<s;++r)if(a===$.aV[r])return!0
return!1},
c1(a,b,c,d){A.Y(b,"start")
if(c!=null){A.Y(c,"end")
if(b>c)A.J(A.Q(b,0,c,"start",null))}return new A.c0(a,b,c,d.h("c0<0>"))},
j7(a,b,c,d){if(t.O.b(a))return new A.bx(a,b,c.h("@<0>").P(d).h("bx<1,2>"))
return new A.aN(a,b,c.h("@<0>").P(d).h("aN<1,2>"))},
hi(a,b,c){var s="count"
if(t.O.b(a)){A.dx(b,s)
A.Y(b,s)
return new A.b_(a,b,c.h("b_<0>"))}A.dx(b,s)
A.Y(b,s)
return new A.af(a,b,c.h("af<0>"))},
a1(){return new A.av("No element")},
ha(){return new A.av("Too few elements")},
ax:function ax(){},
cy:function cy(a,b){this.a=a
this.$ti=b},
aF:function aF(a,b){this.a=a
this.$ti=b},
cb:function cb(a,b){this.a=a
this.$ti=b},
c8:function c8(){},
bs:function bs(a,b){this.a=a
this.$ti=b},
bL:function bL(a){this.a=a},
e:function e(){},
as:function as(){},
c0:function c0(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
b7:function b7(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aN:function aN(a,b,c){this.a=a
this.b=b
this.$ti=c},
bx:function bx(a,b,c){this.a=a
this.b=b
this.$ti=c},
cS:function cS(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
c5:function c5(a,b,c){this.a=a
this.b=b
this.$ti=c},
d8:function d8(a,b){this.a=a
this.b=b},
af:function af(a,b,c){this.a=a
this.b=b
this.$ti=c},
b_:function b_(a,b,c){this.a=a
this.b=b
this.$ti=c},
d3:function d3(a,b){this.a=a
this.b=b},
by:function by(a){this.$ti=a},
cC:function cC(){},
bA:function bA(){},
cq:function cq(){},
i8(a){var s=A.i7(a)
if(s!=null)return s
return"minified:"+a},
i1(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.aU.b(a)},
l(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.aE(a)
return s},
bd(a){var s,r=$.hf
if(r==null)r=$.hf=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
jf(a){var s,r
if(!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(a))return null
s=parseFloat(a)
if(isNaN(s)){r=B.b.ec(a)
if(r==="NaN"||r==="+NaN"||r==="-NaN")return s
return null}return s},
d_(a){var s,r,q,p
if(a instanceof A.f)return A.V(A.an(a),null)
s=J.aX(a)
if(s===B.G||s===B.I||t.o.b(a)){r=B.q(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.V(A.an(a),null)},
jg(a){var s,r,q
if(typeof a=="number"||A.f_(a))return J.aE(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.aG)return a.i(0)
s=$.is()
for(r=0;r<1;++r){q=s[r].ed(a)
if(q!=null)return q}return"Instance of '"+A.d_(a)+"'"},
jc(){return Date.now()},
je(){var s,r
if($.e4!==0)return
$.e4=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.e4=1e6
$.bW=new A.e3(r)},
jh(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
bV(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.a.be(s,10)|55296)>>>0,s&1023|56320)}throw A.a(A.Q(a,0,1114111,null,null))},
jd(a){var s=a.$thrownJsError
if(s==null)return null
return A.a9(s)},
hg(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.E(a,s)
a.$thrownJsError=s
s.stack=b.i(0)}},
fS(a,b){var s,r="index",q=null
if(!A.hQ(b))return new A.a0(!0,b,r,q)
s=J.aD(a)
if(b<0||b>=s)return A.b4(b,s,a,q,r)
return new A.bX(q,q,!0,b,r,"Value not in range")},
kL(a,b,c){if(a>c)return A.Q(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.Q(b,a,c,"end",null)
return new A.a0(!0,b,"end",null)},
fP(a){return new A.a0(!0,a,null,null)},
a(a){return A.E(a,new Error())},
E(a,b){var s
if(a==null)a=new A.ag()
b.dartException=a
s=A.l5
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
l5(){return J.aE(this.dartException)},
J(a,b){throw A.E(a,b==null?new Error():b)},
i(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.J(A.jY(a,b,c),s)},
jY(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.c4("'"+s+"': Cannot "+o+" "+l+k+n)},
N(a){throw A.a(A.a6(a))},
ah(a){var s,r,q,p,o,n
a=A.l0(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.c([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.ef(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
eg(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
hp(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
fB(a,b){var s=b==null,r=s?null:b.method
return new A.cP(a,r,s?null:b.receiver)},
aa(a){if(a==null)return new A.e2(a)
if(a instanceof A.bz)return A.aC(a,a.a)
if(typeof a!=="object")return a
if("dartException" in a)return A.aC(a,a.dartException)
return A.kB(a)},
aC(a,b){if(t.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
kB(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.a.be(r,16)&8191)===10)switch(q){case 438:return A.aC(a,A.fB(A.l(s)+" (Error "+q+")",null))
case 445:case 5007:A.l(s)
return A.aC(a,new A.bU())}}if(a instanceof TypeError){p=$.ia()
o=$.ib()
n=$.ic()
m=$.id()
l=$.ih()
k=$.ii()
j=$.ig()
$.ie()
i=$.ik()
h=$.ij()
g=p.L(s)
if(g!=null)return A.aC(a,A.fB(s,g))
else{g=o.L(s)
if(g!=null){g.method="call"
return A.aC(a,A.fB(s,g))}else if(n.L(s)!=null||m.L(s)!=null||l.L(s)!=null||k.L(s)!=null||j.L(s)!=null||m.L(s)!=null||i.L(s)!=null||h.L(s)!=null)return A.aC(a,new A.bU())}return A.aC(a,new A.d6(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.bZ()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.aC(a,new A.a0(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.bZ()
return a},
a9(a){var s
if(a instanceof A.bz)return a.b
if(a==null)return new A.ck(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.ck(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
i2(a){if(a==null)return J.dv(a)
if(typeof a=="object")return A.bd(a)
return J.dv(a)},
kI(a){if(typeof a=="number")return B.c.gt(a)
if(a instanceof A.dq)return A.bd(a)
return A.i2(a)},
i_(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.p(0,a[s],a[r])}return b},
k7(a,b,c,d,e,f){switch(b){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.a(new A.ew("Unsupported number of arguments for wrapped closure"))},
bo(a,b){var s=a.$identity
if(!!s)return s
s=A.kJ(a,b)
a.$identity=s
return s},
kJ(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.k7)},
iN(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.e7().constructor.prototype):Object.create(new A.br(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.h7(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.iJ(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.h7(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
iJ(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.a("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.iF)}throw A.a("Error in functionType of tearoff")},
iK(a,b,c,d){var s=A.h5
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
h7(a,b,c,d){if(c)return A.iM(a,b,d)
return A.iK(b.length,d,a,b)},
iL(a,b,c,d){var s=A.h5,r=A.iG
switch(b?-1:a){case 0:throw A.a(new A.d0("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
iM(a,b,c){var s,r
if($.h3==null)$.h3=A.h2("interceptor")
if($.h4==null)$.h4=A.h2("receiver")
s=b.length
r=A.iL(s,c,a,b)
return r},
fQ(a){return A.iN(a)},
iF(a,b){return A.eP(v.typeUniverse,A.an(a.a),b)},
h5(a){return a.a},
iG(a){return a.b},
h2(a){var s,r,q,p=new A.br("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.a(A.L("Field name "+a+" not found.",null))},
f5(a){return v.getIsolateTag(a)},
lC(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
kX(a){var s,r,q,p,o,n=$.i0.$1(a),m=$.f3[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.fa[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=$.hX.$2(a,n)
if(q!=null){m=$.f3[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.fa[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.fb(s)
$.f3[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.fa[n]=s
return s}if(p==="-"){o=A.fb(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.i3(a,s)
if(p==="*")throw A.a(A.hq(n))
if(v.leafTags[n]===true){o=A.fb(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.i3(a,s)},
i3(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.fV(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
fb(a){return J.fV(a,!1,null,!!a.$iS)},
kZ(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.fb(s)
else return J.fV(s,c,null,null)},
kT(){if(!0===$.fT)return
$.fT=!0
A.kU()},
kU(){var s,r,q,p,o,n,m,l
$.f3=Object.create(null)
$.fa=Object.create(null)
A.kS()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.i4.$1(o)
if(n!=null){m=A.kZ(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
kS(){var s,r,q,p,o,n,m=B.v()
m=A.bn(B.w,A.bn(B.x,A.bn(B.r,A.bn(B.r,A.bn(B.y,A.bn(B.z,A.bn(B.A(B.q),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.i0=new A.f7(p)
$.hX=new A.f8(o)
$.i4=new A.f9(n)},
bn(a,b){return a(b)||b},
kK(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
j1(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.a(A.ft("Illegal RegExp pattern ("+String(o)+")",a,null))},
l0(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
bw:function bw(){},
bC:function bC(a,b){this.a=a
this.$ti=b},
e3:function e3(a){this.a=a},
bY:function bY(){},
ef:function ef(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
bU:function bU(){},
cP:function cP(a,b,c){this.a=a
this.b=b
this.c=c},
d6:function d6(a){this.a=a},
e2:function e2(a){this.a=a},
bz:function bz(a,b){this.a=a
this.b=b},
ck:function ck(a){this.a=a
this.b=null},
aG:function aG(){},
dI:function dI(){},
dJ:function dJ(){},
ee:function ee(){},
e7:function e7(){},
br:function br(a,b){this.a=a
this.b=b},
d0:function d0(a){this.a=a},
ac:function ac(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
dU:function dU(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
a2:function a2(a,b){this.a=a
this.$ti=b},
bM:function bM(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
bN:function bN(a,b){this.a=a
this.$ti=b},
a8:function a8(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
ad:function ad(a,b){this.a=a
this.$ti=b},
cQ:function cQ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
bK:function bK(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
f7:function f7(a){this.a=a},
f8:function f8(a){this.a=a},
f9:function f9(a){this.a=a},
dS:function dS(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
eK:function eK(a){this.b=a},
aT(a,b,c){},
aB(a){return a},
j8(a,b,c){A.aT(a,b,c)
if(c==null)c=B.a.A(a.byteLength-b,4)
return new Float32Array(a,b,c)},
j9(a,b,c){A.aT(a,b,c)
if(c==null)c=B.a.A(a.byteLength-b,8)
return new Float64Array(a,b,c)},
ja(a,b,c){A.aT(a,b,c)
if(c==null)c=B.a.A(a.byteLength-b,4)
return new Int32Array(a,b,c)},
jb(a){return new Uint8Array(a)},
he(a,b,c){A.aT(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
al(a,b,c){if(a>>>0!==a||a>=c)throw A.a(A.fS(b,a))},
hH(a,b,c){var s
if(!(a>>>0!==a))if(b==null)s=a>c
else s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.a(A.kL(a,b,c))
if(b==null)return c
return b},
bb:function bb(){},
ba:function ba(){},
bR:function bR(){},
eQ:function eQ(a){this.a=a},
cT:function cT(){},
bc:function bc(){},
at:function at(){},
T:function T(){},
aO:function aO(){},
aP:function aP(){},
cU:function cU(){},
bQ:function bQ(){},
cV:function cV(){},
cW:function cW(){},
cX:function cX(){},
bS:function bS(){},
bT:function bT(){},
ce:function ce(){},
cf:function cf(){},
cg:function cg(){},
ch:function ch(){},
fD(a,b){var s=b.c
return s==null?b.c=A.co(a,"G",[b.x]):s},
hh(a){var s=a.w
if(s===6||s===7)return A.hh(a.x)
return s===11||s===12},
jj(a){return a.as},
ds(a){return A.eO(v.typeUniverse,a,!1)},
aU(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.aU(a1,s,a3,a4)
if(r===s)return a2
return A.hy(a1,r,!0)
case 7:s=a2.x
r=A.aU(a1,s,a3,a4)
if(r===s)return a2
return A.hx(a1,r,!0)
case 8:q=a2.y
p=A.bm(a1,q,a3,a4)
if(p===q)return a2
return A.co(a1,a2.x,p)
case 9:o=a2.x
n=A.aU(a1,o,a3,a4)
m=a2.y
l=A.bm(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.fH(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.bm(a1,j,a3,a4)
if(i===j)return a2
return A.hz(a1,k,i)
case 11:h=a2.x
g=A.aU(a1,h,a3,a4)
f=a2.y
e=A.kw(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.hw(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.bm(a1,d,a3,a4)
o=a2.x
n=A.aU(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.fI(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.a(A.cw("Attempted to substitute unexpected RTI kind "+a0))}},
bm(a,b,c,d){var s,r,q,p,o=b.length,n=A.eU(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.aU(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
kx(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.eU(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.aU(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
kw(a,b,c,d){var s,r=b.a,q=A.bm(a,r,c,d),p=b.b,o=A.bm(a,p,c,d),n=b.c,m=A.kx(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.di()
s.a=q
s.b=o
s.c=m
return s},
c(a,b){a[v.arrayRti]=b
return a},
fR(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.kQ(s)
return a.$S()}return null},
kV(a,b){var s
if(A.hh(b))if(a instanceof A.aG){s=A.fR(a)
if(s!=null)return s}return A.an(a)},
an(a){if(a instanceof A.f)return A.t(a)
if(Array.isArray(a))return A.ak(a)
return A.fM(J.aX(a))},
ak(a){var s=a[v.arrayRti],r=t.gn
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
t(a){var s=a.$ti
return s!=null?s:A.fM(a)},
fM(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.k4(a,s)},
k4(a,b){var s=a instanceof A.aG?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.jM(v.typeUniverse,s.name)
b.$ccache=r
return r},
kQ(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.eO(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
kP(a){return A.am(A.t(a))},
kv(a){var s=a instanceof A.aG?A.fR(a):null
if(s!=null)return s
if(t.R.b(a))return J.h1(a).a
if(Array.isArray(a))return A.ak(a)
return A.an(a)},
am(a){var s=a.r
return s==null?a.r=new A.dq(a):s},
a5(a){return A.am(A.eO(v.typeUniverse,a,!1))},
k3(a){var s=this
s.b=A.kt(s)
return s.b(a)},
kt(a){var s,r,q,p
if(a===t.K)return A.kd
if(A.aY(a))return A.kh
s=a.w
if(s===6)return A.k1
if(s===1)return A.hS
if(s===7)return A.k8
r=A.ks(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.aY)){a.f="$i"+q
if(q==="d")return A.kb
if(a===t.m)return A.ka
return A.kg}}else if(s===10){p=A.kK(a.x,a.y)
return p==null?A.hS:p}return A.k_},
ks(a){if(a.w===8){if(a===t.S)return A.hQ
if(a===t.V||a===t.n)return A.kc
if(a===t.N)return A.kf
if(a===t.y)return A.f_}return null},
k2(a){var s=this,r=A.jZ
if(A.aY(s))r=A.jV
else if(s===t.K)r=A.jU
else if(A.bp(s)){r=A.k0
if(s===t.h6)r=A.jS
else if(s===t.dk)r=A.hG
else if(s===t.fQ)r=A.jR
else if(s===t.cg)r=A.jT
else if(s===t.cD)r=A.hE
else if(s===t.an)r=A.hF}else if(s===t.S)r=A.fK
else if(s===t.N)r=A.fL
else if(s===t.y)r=A.eV
else if(s===t.n)r=A.U
else if(s===t.V)r=A.fJ
else if(s===t.m)r=A.cr
s.a=r
return s.a(a)},
k_(a){var s=this
if(a==null)return A.bp(s)
return A.kW(v.typeUniverse,A.kV(a,s),s)},
k1(a){if(a==null)return!0
return this.x.b(a)},
kg(a){var s,r=this
if(a==null)return A.bp(r)
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.aX(a)[s]},
kb(a){var s,r=this
if(a==null)return A.bp(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.f)return!!a[s]
return!!J.aX(a)[s]},
ka(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.f)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
hR(a){if(typeof a=="object"){if(a instanceof A.f)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
jZ(a){var s=this
if(a==null){if(A.bp(s))return a}else if(s.b(a))return a
throw A.E(A.hL(a,s),new Error())},
k0(a){var s=this
if(a==null||s.b(a))return a
throw A.E(A.hL(a,s),new Error())},
hL(a,b){return new A.cm("TypeError: "+A.hr(a,A.V(b,null)))},
hr(a,b){return A.dM(a)+": type '"+A.V(A.kv(a),null)+"' is not a subtype of type '"+b+"'"},
Z(a,b){return new A.cm("TypeError: "+A.hr(a,b))},
k8(a){var s=this
return s.x.b(a)||A.fD(v.typeUniverse,s).b(a)},
kd(a){return a!=null},
jU(a){if(a!=null)return a
throw A.E(A.Z(a,"Object"),new Error())},
kh(a){return!0},
jV(a){return a},
hS(a){return!1},
f_(a){return!0===a||!1===a},
eV(a){if(!0===a)return!0
if(!1===a)return!1
throw A.E(A.Z(a,"bool"),new Error())},
jR(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.E(A.Z(a,"bool?"),new Error())},
fJ(a){if(typeof a=="number")return a
throw A.E(A.Z(a,"double"),new Error())},
hE(a){if(typeof a=="number")return a
if(a==null)return a
throw A.E(A.Z(a,"double?"),new Error())},
hQ(a){return typeof a=="number"&&Math.floor(a)===a},
fK(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.E(A.Z(a,"int"),new Error())},
jS(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.E(A.Z(a,"int?"),new Error())},
kc(a){return typeof a=="number"},
U(a){if(typeof a=="number")return a
throw A.E(A.Z(a,"num"),new Error())},
jT(a){if(typeof a=="number")return a
if(a==null)return a
throw A.E(A.Z(a,"num?"),new Error())},
kf(a){return typeof a=="string"},
fL(a){if(typeof a=="string")return a
throw A.E(A.Z(a,"String"),new Error())},
hG(a){if(typeof a=="string")return a
if(a==null)return a
throw A.E(A.Z(a,"String?"),new Error())},
cr(a){if(A.hR(a))return a
throw A.E(A.Z(a,"JSObject"),new Error())},
hF(a){if(a==null)return a
if(A.hR(a))return a
throw A.E(A.Z(a,"JSObject?"),new Error())},
hT(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.V(a[q],b)
return s},
ko(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.hT(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.V(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
hM(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=", ",a0=null
if(a3!=null){s=a3.length
if(a2==null)a2=A.c([],t.s)
else a0=a2.length
r=a2.length
for(q=s;q>0;--q)a2.push("T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a){o=o+n+a2[a2.length-1-q]
m=a3[q]
l=m.w
if(!(l===2||l===3||l===4||l===5||m===p))o+=" extends "+A.V(m,a2)}o+=">"}else o=""
p=a1.x
k=a1.y
j=k.a
i=j.length
h=k.b
g=h.length
f=k.c
e=f.length
d=A.V(p,a2)
for(c="",b="",q=0;q<i;++q,b=a)c+=b+A.V(j[q],a2)
if(g>0){c+=b+"["
for(b="",q=0;q<g;++q,b=a)c+=b+A.V(h[q],a2)
c+="]"}if(e>0){c+=b+"{"
for(b="",q=0;q<e;q+=3,b=a){c+=b
if(f[q+1])c+="required "
c+=A.V(f[q+2],a2)+" "+f[q]}c+="}"}if(a0!=null){a2.toString
a2.length=a0}return o+"("+c+") => "+d},
V(a,b){var s,r,q,p,o,n,m=a.w
if(m===5)return"erased"
if(m===2)return"dynamic"
if(m===3)return"void"
if(m===1)return"Never"
if(m===4)return"any"
if(m===6){s=a.x
r=A.V(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(m===7)return"FutureOr<"+A.V(a.x,b)+">"
if(m===8){p=A.kA(a.x)
o=a.y
return o.length>0?p+("<"+A.hT(o,b)+">"):p}if(m===10)return A.ko(a,b)
if(m===11)return A.hM(a,b,null)
if(m===12)return A.hM(a.x,b,a.y)
if(m===13){n=a.x
return b[b.length-1-n]}return"?"},
kA(a){var s=A.i7(a)
if(s!=null)return s
return"minified:"+a},
jN(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
jM(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.eO(a,b,!1)
else if(typeof m=="number"){s=m
r=A.cp(a,5,"#")
q=A.eU(s)
for(p=0;p<s;++p)q[p]=r
o=A.co(a,b,q)
n[b]=o
return o}else return m},
jK(a,b){return A.hC(a.tR,b)},
jJ(a,b){return A.hC(a.eT,b)},
eO(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.hA(a,null,b,!1)
r.set(b,s)
return s},
eP(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.hA(a,b,c,!0)
q.set(c,r)
return r},
jL(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.fH(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
hA(a,b,c,d){return A.jB(A.jv(a,b,c,d))},
aA(a,b){b.a=A.k2
b.b=A.k3
return b},
cp(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.a3(null,null)
s.w=b
s.as=c
r=A.aA(a,s)
a.eC.set(c,r)
return r},
hy(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.jH(a,b,r,c)
a.eC.set(r,s)
return s},
jH(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.aY(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.bp(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.a3(null,null)
q.w=6
q.x=b
q.as=c
return A.aA(a,q)},
hx(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.jF(a,b,r,c)
a.eC.set(r,s)
return s},
jF(a,b,c,d){var s,r
if(d){s=b.w
if(A.aY(b)||b===t.K)return b
else if(s===1)return A.co(a,"G",[b])
else if(b===t.P||b===t.T)return t.eH}r=new A.a3(null,null)
r.w=7
r.x=b
r.as=c
return A.aA(a,r)},
jI(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.a3(null,null)
s.w=13
s.x=b
s.as=q
r=A.aA(a,s)
a.eC.set(q,r)
return r},
cn(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
jE(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
co(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.cn(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.a3(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.aA(a,r)
a.eC.set(p,q)
return q},
fH(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.cn(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.a3(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.aA(a,o)
a.eC.set(q,n)
return n},
hz(a,b,c){var s,r,q="+"+(b+"("+A.cn(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.a3(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.aA(a,s)
a.eC.set(q,r)
return r},
hw(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.cn(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.cn(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.jE(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.a3(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.aA(a,p)
a.eC.set(r,o)
return o},
fI(a,b,c,d){var s,r=b.as+("<"+A.cn(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.jG(a,b,c,r,d)
a.eC.set(r,s)
return s},
jG(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.eU(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.aU(a,b,r,0)
m=A.bm(a,c,r,0)
return A.fI(a,n,m,c!==m)}}l=new A.a3(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.aA(a,l)},
jv(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
jB(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.jx(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.ht(a,r,l,k,!1)
else if(q===46)r=A.ht(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.aS(a.u,a.e,k.pop()))
break
case 94:k.push(A.jI(a.u,k.pop()))
break
case 35:k.push(A.cp(a.u,5,"#"))
break
case 64:k.push(A.cp(a.u,2,"@"))
break
case 126:k.push(A.cp(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.jz(a,k)
break
case 38:A.jy(a,k)
break
case 63:p=a.u
k.push(A.hy(p,A.aS(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.hx(p,A.aS(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.jw(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.hu(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.jC(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.aS(a.u,a.e,m)},
jx(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
ht(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.jN(s,o.x)[p]
if(n==null)A.J('No "'+p+'" in "'+A.jj(o)+'"')
d.push(A.eP(s,o,n))}else d.push(p)
return m},
jz(a,b){var s,r=a.u,q=A.hs(a,b),p=b.pop()
if(typeof p=="string")b.push(A.co(r,p,q))
else{s=A.aS(r,a.e,p)
switch(s.w){case 11:b.push(A.fI(r,s,q,a.n))
break
default:b.push(A.fH(r,s,q))
break}}},
jw(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.hs(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.aS(p,a.e,o)
q=new A.di()
q.a=s
q.b=n
q.c=m
b.push(A.hw(p,r,q))
return
case-4:b.push(A.hz(p,b.pop(),s))
return
default:throw A.a(A.cw("Unexpected state under `()`: "+A.l(o)))}},
jy(a,b){var s=b.pop()
if(0===s){b.push(A.cp(a.u,1,"0&"))
return}if(1===s){b.push(A.cp(a.u,4,"1&"))
return}throw A.a(A.cw("Unexpected extended operation "+A.l(s)))},
hs(a,b){var s=b.splice(a.p)
A.hu(a.u,a.e,s)
a.p=b.pop()
return s},
aS(a,b,c){if(typeof c=="string")return A.co(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.jA(a,b,c)}else return c},
hu(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.aS(a,b,c[s])},
jC(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.aS(a,b,c[s])},
jA(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.a(A.cw("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.a(A.cw("Bad index "+c+" for "+b.i(0)))},
kW(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.F(a,b,null,c,null)
r.set(c,s)}return s},
F(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.aY(d))return!0
s=b.w
if(s===4)return!0
if(A.aY(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.F(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.F(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.F(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.F(a,b.x,c,d,e))return!1
return A.F(a,A.fD(a,b),c,d,e)}if(s===6)return A.F(a,p,c,d,e)&&A.F(a,b.x,c,d,e)
if(q===7){if(A.F(a,b,c,d.x,e))return!0
return A.F(a,b,c,A.fD(a,d),e)}if(q===6)return A.F(a,b,c,p,e)||A.F(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.b8)return!0
o=s===10
if(o&&d===t.gT)return!0
if(q===12){if(b===t.g)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.F(a,j,c,i,e)||!A.F(a,i,e,j,c))return!1}return A.hP(a,b.x,c,d.x,e)}if(q===11){if(b===t.g)return!0
if(p)return!1
return A.hP(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.k9(a,b,c,d,e)}if(o&&q===10)return A.ke(a,b,c,d,e)
return!1},
hP(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.F(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.F(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.F(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.F(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.F(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
k9(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.eP(a,b,r[o])
return A.hD(a,p,null,c,d.y,e)}return A.hD(a,b.y,null,c,d.y,e)},
hD(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.F(a,b[s],d,e[s],f))return!1
return!0},
ke(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.F(a,r[s],c,q[s],e))return!1
return!0},
bp(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.aY(a))if(s!==6)r=s===7&&A.bp(a.x)
return r},
aY(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
hC(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
eU(a){return a>0?new Array(a):v.typeUniverse.sEA},
a3:function a3(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
di:function di(){this.c=this.b=this.a=null},
dq:function dq(a){this.a=a},
dh:function dh(){},
cm:function cm(a){this.a=a},
jq(){var s,r,q
if(self.scheduleImmediate!=null)return A.kD()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.bo(new A.em(s),1)).observe(r,{childList:true})
return new A.el(s,r,q)}else if(self.setImmediate!=null)return A.kE()
return A.kF()},
jr(a){self.scheduleImmediate(A.bo(new A.en(a),0))},
js(a){self.setImmediate(A.bo(new A.eo(a),0))},
jt(a){A.ho(B.m,a)},
ho(a,b){var s=B.a.A(a.a,1000)
return A.jD(s<0?0:s,b)},
jD(a,b){var s=new A.eM()
s.cJ(a,b)
return s},
A(a){return new A.d9(new A.o($.m,a.h("o<0>")),a.h("d9<0>"))},
z(a,b){a.$2(0,null)
b.b=!0
return b.a},
n(a,b){A.jW(a,b)},
y(a,b){b.ag(a)},
x(a,b){b.ah(A.aa(a),A.a9(a))},
jW(a,b){var s,r,q=new A.eW(b),p=new A.eX(b)
if(a instanceof A.o)a.c5(q,p,t.z)
else{s=t.z
if(a instanceof A.o)a.bp(q,p,s)
else{r=new A.o($.m,t.eI)
r.a=8
r.c=a
r.c5(q,p,s)}}},
B(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.m
return r.ba(r,new A.f2(s))},
hv(a,b,c){return 0},
dy(a){var s
if(t.C.b(a)){s=a.ga7()
if(s!=null)return s}return B.l},
h9(a,b){var s=a==null?b.a(a):a,r=new A.o($.m,b.h("o<0>"))
r.a8(s)
return r},
dO(a,b){var s
if(!b.b(null))throw A.a(A.dw(null,"computation","The type parameter is not nullable"))
s=new A.o($.m,b.h("o<0>"))
A.jm(a,new A.dP(null,s,b))
return s},
k5(a,b){var s=$.m
if(s===B.h)return null
s.d0(s,a,b)
return null},
hN(a,b){if($.m!==B.h)A.k5(a,b)
if(b==null)if(t.C.b(a)){b=a.ga7()
if(b==null){A.hg(a,B.l)
b=B.l}}else b=B.l
else if(t.C.b(a))A.hg(a,b)
return new A.X(a,b)},
fF(a,b,c){var s,r,q,p,o={},n=o.a=a
while(s=n.a,(s&4)!==0){n=n.c
o.a=n}if(n===b){s=A.hj()
b.b_(new A.X(new A.a0(!0,n,null,"Cannot complete a future with itself"),s))
return}r=b.a&1
s=n.a=s|r
if((s&24)===0){q=b.c
b.a=b.a&1|4
b.c=n
n.bV(q)
return}if(!c)if(b.c==null)n=(s&16)===0||r!==0
else n=!1
else n=!0
if(n){q=b.ad()
b.au(o.a)
A.aR(b,q)
return}b.a^=2
p=b.b
p.ae(p,new A.eA(o,b))},
aR(a,b){var s,r,q,p,o,n,m,l,k,j,i,h={},g=h.a=a
for(;;){s={}
r=g.a
q=(r&16)===0
p=!q
if(b==null){if(p&&(r&1)===0){r=g.c
g=g.b
g.a0(g,r.a,r.b)}return}s.a=b
o=b.a
for(g=b;o!=null;g=o,o=n){g.a=null
A.aR(h.a,g)
s.a=o
n=o.a}m=h.a.c
s.b=p
s.c=m
if(q){r=g.c
r=(r&1)!==0||(r&15)===8}else r=!0
if(r){l=g.b.b
k=$.m
if(k!==l)$.m=l
else k=null
g=g.c
if((g&15)===8)new A.eE(s,h,p).$0()
else if(q){if((g&1)!==0)new A.eD(s,m).$0()}else if((g&2)!==0)new A.eC(h,s).$0()
if(k!=null)$.m=k
g=s.c
if(g instanceof A.o){r=s.a.$ti
r=r.h("G<2>").b(g)||!r.y[1].b(g)}else r=!1
if(r){j=s.a.b
if((g.a&24)!==0){i=j.c
j.c=null
b=j.aJ(i)
j.a=g.a&30|j.a&1
j.c=g.c
h.a=g
continue}else A.fF(g,j,!0)
return}}j=s.a.b
i=j.c
j.c=null
b=j.aJ(i)
g=s.b
r=s.c
if(!g){j.a=8
j.c=r}else{j.a=j.a&1|16
j.c=r}h.a=j
g=j}},
kp(a,b){if(t.Q.b(a))return b.ba(b,a)
if(t.x.b(a))return b.aI(b,a)
throw A.a(A.dw(a,"onError",u.c))},
kk(){var s,r
for(s=$.bl;s!=null;s=$.bl){$.ct=null
r=s.b
$.bl=r
if(r==null)$.cs=null
s.a.$0()}},
ku(){$.fN=!0
try{A.kk()}finally{$.ct=null
$.fN=!1
if($.bl!=null)$.fZ().$1(A.hY())}},
hV(a){var s=new A.da(a),r=$.cs
if(r==null){$.bl=$.cs=s
if(!$.fN)$.fZ().$1(A.hY())}else $.cs=r.b=s},
kr(a){var s,r,q,p=$.bl
if(p==null){A.hV(a)
$.ct=$.cs
return}s=new A.da(a)
r=$.ct
if(r==null){s.b=p
$.bl=$.ct=s}else{q=r.b
s.b=q
$.ct=r.b=s
if(q==null)$.cs=s}},
i6(a){var s=$.m
if(B.h===s){A.fO(B.h,a)
return}A.fO(s,s.a4(s,a))
return},
lh(a){A.dr(a,"stream",t.K)
return new A.dm()},
hk(a){return new A.c6(null,null,a.h("c6<0>"))},
hU(a){return},
ju(a,b){if(b==null)b=A.kH()
if(t.k.b(b))return a.ba(a,b)
if(t.d5.b(b))return a.aI(a,b)
throw A.a(A.L("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
km(a,b){var s=$.m
s.a0(s,a,b)},
kl(){},
jm(a,b){var s=$.m
if(s===B.h)return s.bM(s,a,b)
return s.bM(s,a,s.dE(b))},
kq(a,b){A.kr(new A.f1(a,b))},
fO(a,b){if(B.h!==a)b=a.ce(b,t.H)
A.hV(b)},
em:function em(a){this.a=a},
el:function el(a,b,c){this.a=a
this.b=b
this.c=c},
en:function en(a){this.a=a},
eo:function eo(a){this.a=a},
eM:function eM(){},
eN:function eN(a,b){this.a=a
this.b=b},
d9:function d9(a,b){this.a=a
this.b=!1
this.$ti=b},
eW:function eW(a){this.a=a},
eX:function eX(a){this.a=a},
f2:function f2(a){this.a=a},
dp:function dp(a){var _=this
_.a=a
_.e=_.d=_.c=_.b=null},
bk:function bk(a,b){this.a=a
this.$ti=b},
X:function X(a,b){this.a=a
this.b=b},
aw:function aw(a,b){this.a=a
this.$ti=b},
c7:function c7(a,b,c,d,e,f,g){var _=this
_.ay=0
_.CW=_.ch=null
_.w=a
_.a=b
_.b=c
_.c=d
_.d=e
_.e=f
_.r=_.f=null
_.$ti=g},
db:function db(){},
c6:function c6(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.r=_.e=_.d=null
_.$ti=c},
dP:function dP(a,b,c){this.a=a
this.b=b
this.c=c},
dd:function dd(){},
aj:function aj(a,b){this.a=a
this.$ti=b},
az:function az(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
o:function o(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
ex:function ex(a,b){this.a=a
this.b=b},
eB:function eB(a,b){this.a=a
this.b=b},
eA:function eA(a,b){this.a=a
this.b=b},
ez:function ez(a,b){this.a=a
this.b=b},
ey:function ey(a,b){this.a=a
this.b=b},
eE:function eE(a,b,c){this.a=a
this.b=b
this.c=c},
eF:function eF(a,b){this.a=a
this.b=b},
eG:function eG(a){this.a=a},
eD:function eD(a,b){this.a=a
this.b=b},
eC:function eC(a,b){this.a=a
this.b=b},
da:function da(a){this.a=a
this.b=null},
bh:function bh(){},
e8:function e8(a,b){this.a=a
this.b=b},
e9:function e9(a,b){this.a=a
this.b=b},
c9:function c9(){},
de:function de(){},
dc:function dc(){},
er:function er(a,b,c){this.a=a
this.b=b
this.c=c},
eq:function eq(a){this.a=a},
cl:function cl(){},
dg:function dg(){},
df:function df(a){this.b=a
this.a=null},
eu:function eu(a,b){this.b=a
this.c=b
this.a=null},
et:function et(){},
dk:function dk(){this.a=0
this.c=this.b=null},
eL:function eL(a,b){this.a=a
this.b=b},
ca:function ca(a){this.a=1
this.b=a
this.c=null},
dm:function dm(){},
ei:function ei(){},
ek:function ek(a,b,c){this.a=a
this.b=b
this.c=c},
ej:function ej(a,b){this.a=a
this.b=b},
f1:function f1(a,b){this.a=a
this.b=b},
cR(a,b,c){return A.i_(a,new A.ac(b.h("@<0>").P(c).h("ac<1,2>")))},
K(a,b){return new A.ac(a.h("@<0>").P(b).h("ac<1,2>"))},
j3(a){return new A.cd(a.h("cd<0>"))},
fG(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
j4(a,b){var s,r,q=A.j3(b)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.N)(a),++r)q.v(0,b.a(a[r]))
return q},
fC(a){var s,r
if(A.fU(a))return"{...}"
s=new A.bi("")
try{r={}
$.aV.push(a)
s.a+="{"
r.a=!0
a.bh(0,new A.e0(r,s))
s.a+="}"}finally{$.aV.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
cd:function cd(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
eJ:function eJ(a){this.a=a
this.b=null},
dj:function dj(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
k:function k(){},
b9:function b9(){},
e_:function e_(a){this.a=a},
e0:function e0(a,b){this.a=a
this.b=b},
bf:function bf(){},
cj:function cj(){},
jP(a,b,c){var s,r,q,p=c-b
if(p<=4096)s=$.io()
else s=new Uint8Array(p)
for(r=0;r<p;++r){q=a[b+r]
if((q&255)!==q)q=255
s[r]=q}return s},
jO(a,b,c,d){var s=a?$.im():$.il()
if(s==null)return null
if(0===c&&d===b.length)return A.hB(s,b)
return A.hB(s,b.subarray(c,d))},
hB(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
jQ(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
eT:function eT(){},
eS:function eS(){},
eR:function eR(a){this.a=a
this.b=16
this.c=0},
kM(a){var s=A.jf(a)
if(s!=null)return s
throw A.a(A.ft("Invalid double",a,null))},
iP(a,b){a=A.E(a,new Error())
a.stack=b.i(0)
throw a},
M(a,b,c,d){var s,r=c?J.fz(a,d):J.fy(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
j5(a,b,c){var s,r,q=A.c([],c.h("h<0>"))
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.N)(a),++r)q.push(a[r])
q.$flags=1
return q},
bO(a,b){var s,r
if(Array.isArray(a))return A.c(a.slice(0),b.h("h<0>"))
s=A.c([],b.h("h<0>"))
for(r=J.W(a);r.l();)s.push(r.gm())
return s},
fE(a,b,c){var s,r
A.Y(b,"start")
s=c-b
if(s<0)throw A.a(A.Q(c,b,null,"end",null))
if(s===0)return""
r=A.jl(a,b,c)
return r},
jl(a,b,c){var s=a.length
if(b>=s)return""
return A.jh(a,b,c==null||c>s?s:c)},
ji(a){return new A.dS(a,A.j1(a,!1,!0,!1,!1,""))},
hm(a,b,c){var s=J.W(b)
if(!s.l())return a
if(c.length===0){do a+=A.l(s.gm())
while(s.l())}else{a+=A.l(s.gm())
while(s.l())a=a+c+A.l(s.gm())}return a},
hj(){return A.a9(new Error())},
fs(a){return new A.ap(a)},
iO(a,b){var s,r,q=A.K(t.N,b)
for(s=0;s<2;++s){r=a[s]
q.p(0,r.b,r)}return q},
dM(a){if(typeof a=="number"||A.f_(a)||a==null)return J.aE(a)
if(typeof a=="string")return JSON.stringify(a)
return A.jg(a)},
iQ(a,b){A.dr(a,"error",t.K)
A.dr(b,"stackTrace",t.l)
A.iP(a,b)},
cw(a){return new A.cv(a)},
L(a,b){return new A.a0(!1,null,b,a)},
dw(a,b,c){return new A.a0(!0,a,b,c)},
dx(a,b){return a},
Q(a,b,c,d,e){return new A.bX(b,c,!0,a,d,"Invalid value")},
aQ(a,b,c){if(0>a||a>c)throw A.a(A.Q(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.a(A.Q(b,a,c,"end",null))
return b}return c},
Y(a,b){if(a<0)throw A.a(A.Q(a,0,null,b,null))
return a},
b4(a,b,c,d,e){return new A.cL(b,!0,a,e,"Index out of range")},
ai(a){return new A.c4(a)},
hq(a){return new A.d5(a)},
c_(a){return new A.av(a)},
a6(a){return new A.cz(a)},
ft(a,b,c){return new A.dN(a,b,c)},
iV(a,b,c){var s,r
if(A.fU(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.c([],t.s)
$.aV.push(a)
try{A.ki(a,s)}finally{$.aV.pop()}r=A.hm(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
fw(a,b,c){var s,r
if(A.fU(a))return b+"..."+c
s=new A.bi(b)
$.aV.push(a)
try{r=s
r.a=A.hm(r.a,a,", ")}finally{$.aV.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
ki(a,b){var s,r,q,p,o,n,m,l=a.gn(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.l())return
s=A.l(l.gm())
b.push(s)
k+=s.length+2;++j}if(!l.l()){if(j<=5)return
r=b.pop()
q=b.pop()}else{p=l.gm();++j
if(!l.l()){if(j<=4){b.push(A.l(p))
return}r=A.l(p)
q=b.pop()
k+=r.length+2}else{o=l.gm();++j
for(;l.l();p=o,o=n){n=l.gm();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
k-=b.pop().length+2;--j}b.push("...")
return}}q=A.l(p)
r=A.l(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)b.push(m)
b.push(q)
b.push(r)},
ap:function ap(a){this.a=a},
ev:function ev(){},
v:function v(){},
cv:function cv(a){this.a=a},
ag:function ag(){},
a0:function a0(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bX:function bX(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
cL:function cL(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
c4:function c4(a){this.a=a},
d5:function d5(a){this.a=a},
av:function av(a){this.a=a},
cz:function cz(a){this.a=a},
cY:function cY(){},
bZ:function bZ(){},
ew:function ew(a){this.a=a},
dN:function dN(a,b,c){this.a=a
this.b=b
this.c=c},
j:function j(){},
P:function P(a,b,c){this.a=a
this.b=b
this.$ti=c},
D:function D(){},
f:function f(){},
dn:function dn(){},
bg:function bg(){this.b=this.a=0},
bi:function bi(a){this.a=a},
kR(){return v.G},
fx(a,b){var s,r,q,p,o
if(b.length===0)return!1
s=b.split(".")
r=v.G
for(q=s.length,p=0;p<q;++p,r=o){o=r[s[p]]
A.hF(o)
if(o==null)return!1}return a instanceof t.g.a(r)},
e1:function e1(a){this.a=a},
jX(a,b,c){if(c>=1)return a.$1(b)
return a.$0()},
l_(a,b){var s=new A.o($.m,b.h("o<0>")),r=new A.aj(s,b.h("aj<0>"))
a.then(A.bo(new A.fc(r),1),A.bo(new A.fd(r),1))
return s},
fc:function fc(a){this.a=a},
fd:function fd(a){this.a=a},
dW(a,b){var s=0,r=A.A(t.gS),q,p,o,n,m,l,k,j,i,h,g,f,e,d
var $async$dW=A.B(function(c,a0){if(c===1)return A.x(a0,r)
for(;;)switch(s){case 0:g=A.hk(t.Y)
f=$.m
e=new A.o(f,t.D)
d=new A.bg()
$.dt()
d.ap()
p=b.f
o=t.s
n=A.c([],o)
o=A.c([],o)
m=A.c([],t.dV)
l=A.M(8,null,!1,t.c2)
k=A.c([],t.Z)
j=A.c([],t.dC)
i=t.S
j=new A.dR(a,b.a,n,o,m,l,k,j,new A.bg(),new Float64Array(64),A.K(i,t.dL),p)
k=A.hk(t.gL)
l=t.N
m=new A.bg()
m.ap()
h=new A.bP(b,j,g,new A.aj(new A.o(f,t.bN),t.gQ),new A.aj(e,t.ez),d,a,b.b,b.c,b.e,p,A.K(i,t.c),A.K(i,t.gK),k,A.K(l,t.g4),A.K(l,t.I),A.K(l,t.W),m)
h.fx=j.ao()
h.aK()
s=3
return A.n(e,$async$dW)
case 3:q=h
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$dW,r)},
cJ:function cJ(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
bP:function bP(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
_.cx=a
_.cy=b
_.db=c
_.dx=d
_.dy=e
_.fr=f
_.fx=$
_.a=g
_.b=h
_.c=i
_.d=j
_.e=k
_.f=l
_.r=m
_.w=0
_.x=n
_.y=!1
_.z=o
_.Q=p
_.as=q
_.ax=_.at=0
_.ay=r
_.CW=_.ch=0},
dV:function dV(a){this.a=a},
b3:function b3(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
bF:function bF(a,b,c){this.a=a
this.b=b
this.c=c},
cK:function cK(a,b,c){this.a=a
this.b=b
this.c=c},
aq:function aq(a,b,c,d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n},
hO(a,b,c,d,e,f){var s,r,q,p,o=c/d
for(s=e.$flags|0,r=0;r<f;++r){q=a[r]
p=b[r]
s&2&&A.i(e)
e[r]=q+(p-q)*o}},
iS(a){var s
if(a.length<3||a.charCodeAt(0)!==67)return!1
s=a.charCodeAt(1)
if(s>=48&&s<56)return!0
return B.b.E(a,"CDF")},
ci:function ci(a,b,c){this.a=a
this.b=b
this.c=c},
bG:function bG(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0},
bE:function bE(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=!1
_.r=f},
dl:function dl(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
dR:function dR(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=b
_.c=$
_.d=c
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.z=_.y=0
_.Q=!1
_.as=!0
_.at=i
_.ax=j
_.ay=null
_.ch=k
_.CW=l},
es:function es(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
eZ(a){var s,r=A.c([],t.t)
for(s=J.W(t.ee.a(a));s.l();)r.push(B.c.Z(A.U(s.gm())))
return r},
iR(a){var s,r
A:{if(a instanceof A.aI){s=["c",a.a,a.b]
break A}if(a instanceof A.b2){r=a.a
s=["e",r.a,r.b,r.c,r.d]
break A}if(a instanceof A.bD){s=["d",a.a,a.b,a.c,a.d]
break A}if(a instanceof A.b1){s=["x",a.a,a.b,a.c]
break A}s=null}return s},
hJ(a){var s,r,q=A.U(a.j(0,"highpass")),p=A.U(a.j(0,"notch")),o=A.eV(a.j(0,"averageReference")),n=A.eZ(a.j(0,"exclude"))
n=A.j4(n,A.ak(n).c)
s=a.j(0,"referenceOf")
s=s==null?null:A.eZ(s)
r=a.j(0,"meanOf")
return new A.cA(q,p,o,n,s,r==null?null:A.eZ(r))},
hI(a){var s,r,q=A.eZ(a),p=A.c([],t.fW)
for(s=0;r=s+1,r<q.length;s+=2)p.push(new A.bu(q[s],q[r]))
return p},
kN(a){var s,r,q,p=a.f,o=p.length,n=new Float64Array(o*5)
for(s=0;s<o;++s){r=p[s]
q=s*5
n[q]=r.a
n[q+1]=r.b
n[q+2]=r.c
n[q+3]=r.d
n[q+4]=r.e}p=a.d
o=a.e
if(p===o)o=null
return A.cR(["samples",a.a,"start",a.b,"step",a.c,"min",p,"max",o,"stats",n,"samplingRate",a.r,"approximate",a.w,"binMean",a.x,"binStd",a.y],t.N,t.X)},
dQ:function dQ(a,b){var _=this
_.a=a
_.b=!1
_.d=_.c=0
_.e=b},
l1(){var s,r,q={},p=v.G
q.a=null
s=new A.fp(p)
s=new A.fk(q,new A.fm(q,s),new A.fh(s))
if(typeof s=="function")A.J(A.L("Attempting to rewrap a JS function.",null))
r=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.jX,s)
r[$.fX()]=s
p.onmessage=r},
fp:function fp(a){this.a=a},
fm:function fm(a,b){this.a=a
this.b=b},
fn:function fn(a,b){this.a=a
this.b=b},
fo:function fo(a){this.a=a},
fh:function fh(a){this.a=a},
fi:function fi(a,b){this.a=a
this.b=b},
fj:function fj(a,b){this.a=a
this.b=b},
fk:function fk(a,b,c){this.a=a
this.b=b
this.c=c},
fl:function fl(a){this.a=a},
fe:function fe(a,b){this.a=a
this.b=b},
ff:function ff(a,b){this.a=a
this.b=b},
fg:function fg(a){this.a=a},
fu(){var s,r,q,p,o=A.c([],t.b2),n=[]
for(s=t.fn,r=t.h,q=0;q<8;++q)n.push(new A.cD(q,A.c([],s),A.c([],r)))
p=A.j5(n,!1,t.gu)
p.$flags=3
return new A.cG(new A.ec(new A.ed(),new A.eb()),new A.dK(o),p,A.c([],t.aH),new A.bi(""))},
ky(a){var s,r,q,p=a.length
for(s=p;s>0;s=r){r=s-1
q=a.charCodeAt(r)
if(q!==10&&q!==13)break}return s===p?a:B.b.H(a,0,s)},
hW(a){var s=A.c(a.split("\t"),t.s)
if(B.d.gdX(s).length===0)s.pop()
return s},
H(a,b){var s,r,q,p,o,n,m=a.length,l=0
for(;;){s=l<m
if(s){r=a.charCodeAt(l)
if(r!==32)r=r>=9&&r<=13
else r=!0}else r=!1
if(!r)break;++l}if(s){s=a[l]
s=s==="+"||s==="-"}else s=!1
if(s){q=a[l]==="-";++l}else q=!1
s=!1
if(b===16){r=l+2
if(r<m)if(a[l]==="0"){s=a[l+1]
s=(s==="x"||s==="X")&&A.hK(a.charCodeAt(r),b)!=null}}if(s)l+=2
for(p=0,o=0;l<m;){n=A.hK(a.charCodeAt(l),b)
if(n==null)break
p=p*b+n;++o;++l}if(o===0)return null
return q?-p:p},
hK(a,b){var s
if(a>=48&&a<=57)s=a-48
else if(a>=97&&a<=122)s=a-97+10
else if(a>=65&&a<=90)s=a-65+10
else return null
return s<b?s:null},
kz(a){var s,r,q=a.length,p=0
for(;;){if(p<q){s=a.charCodeAt(p)
if(s!==32)s=s>=9&&s<=13
else s=!0}else s=!1
if(!s)break;++p}r=$.ip().dO(B.b.U(a,p))
if(r==null)q=null
else{q=r.b[0]
q.toString
q=A.kM(q)}return q},
cG:function cG(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=0
_.f=""
_.r=e},
ed:function ed(){},
eb:function eb(){},
ec:function ec(a,b){this.a=a
this.b=b},
cx:function cx(){},
dK:function dK(a){this.d=a
this.at=!1
this.ay=-1},
bt:function bt(){this.w=this.f=this.d=0},
d7:function d7(){},
cD:function cD(a,b,c){var _=this
_.a=a
_.c=!1
_.d=0
_.e=""
_.r=_.f=0
_.w=b
_.x=c},
cB:function cB(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
a7:function a7(){},
aI:function aI(a,b){this.a=a
this.b=b},
b2:function b2(a){this.a=a},
b1:function b1(a,b,c){this.a=a
this.b=b
this.c=c},
bD:function bD(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
d1:function d1(a,b,c){this.a=a
this.b=b
this.c=c},
eY:function eY(){},
f0:function f0(){},
cH:function cH(a){this.b=a},
cI:function cI(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.d=c
_.f=_.e=0
_.r=!1
_.x=_.w=0
_.y=""
_.z=d
_.Q=e
_.as=f
_.at=g
_.ax=h
_.ay=i
_.ch=j
_.CW=k},
b6:function b6(a,b){this.a=a
this.b=b},
dX:function dX(a,b,c){this.a=a
this.b=b
this.d=c},
dY(a){return $.j6.e1(a,new A.dZ(a))},
b8:function b8(a,b,c){var _=this
_.a=a
_.b=b
_.c=null
_.d=c},
dZ:function dZ(a){this.a=a},
jk(a){var s,r,q,p,o,n=B.d.al(a,0,new A.e6()),m=new Float64Array(n)
for(s=a.length,r=0,q=0;q<a.length;a.length===s||(0,A.N)(a),++q,r=o){p=a[q].a
o=r+p.length
B.f.G(m,r,o,p)}s=new A.au(m)
s.aX(m)
return s},
i5(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h=J.R(a)
if(h.gF(a))return
s=A.c([],t.t)
for(r=b.length,q=0;q<b.length;b.length===r||(0,A.N)(b),++q){p=b[q]
if(p>=0&&p<h.gk(a))s.push(p)}if(s.length===0)return
d=J.aD(h.gD(a))
for(o=c;o<d;++o){for(r=s.length,n=0,m=0,q=0;q<s.length;s.length===r||(0,A.N)(s),++q){l=J.aZ(h.j(a,s[q]),o)
if(isNaN(l))continue
n+=l;++m}if(m===0)continue
k=n/m
for(r=h.gn(a);r.l();){j=r.gm()
i=J.R(j)
i.p(j,o,i.j(j,o)-k)}}},
kC(a,b){var s,r,q,p
if(b.c){s=A.c([],t.t)
for(r=J.R(a),q=b.d,p=0;p<r.gk(a);++p)if(!q.bg(0,p))s.push(p)
A.i5(a,s,0,null)}else{s=b.e
if(s!=null)A.i5(a,s,0,null)}},
au:function au(a){this.a=a},
e6:function e6(){},
iI(a){var s,r,q,p,o,n,m,l,k,j,i
for(s=a.length,r=0,q=1/0,p=-1/0,o=0/0,n=0,m=0,l=0;l<s;++l){k=a[l]
if(isNaN(k))continue
if(r===0)o=k
if(k<q)q=k
if(k>p)p=k
j=k-o
n+=j
m+=j*j;++r}if(r===0)return new A.ae(0/0,0/0,0/0,0/0,0)
i=n/r
return new A.ae(q,p,o+i,Math.sqrt(Math.max(0,m/r-i*i)),r)},
eH:function eH(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ay:function ay(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.f=_.e=!1},
dz:function dz(){},
dH:function dH(a,b){this.a=a
this.b=b},
dF:function dF(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
dD:function dD(){},
dE:function dE(){},
dG:function dG(a,b){this.a=a
this.b=b},
dA:function dA(){},
dB:function dB(){},
dC:function dC(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
d4:function d4(a){this.b=a},
bv:function bv(a){this.b=a},
ep:function ep(a,b){this.a=a
this.b=b},
hZ(a){var s=t.ak
return s.b(a)?s.a(a).byteLength:J.aD(a)*8},
be:function be(a,b){this.a=a
this.b=b},
hn(a){var s=A.c([],t.p),r=new Float64Array(a),q=new Float64Array(a),p=new Float64Array(a),o=new Float64Array(a),n=new Float64Array(a)
r=new A.c2(a,s,r,q,p,o,n,new Int32Array(a))
q=a*4
s.push(new A.cc(q,new Float32Array(q*64)))
r.bZ()
return r},
ea(a){var s,r
for(s=64,r=0;r<a;++r)s*=4
return s},
ae:function ae(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
c2:function c2(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=0
_.d=c
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.y=0
_.z=!1},
cc:function cc(a,b){this.a=a
this.b=b
this.c=0},
bu:function bu(a,b){this.a=a
this.b=b},
cA:function cA(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
dL:function dL(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
b0:function b0(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
e5:function e5(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
d2:function d2(a,b,c){this.a=a
this.b=b
this.c=c},
aH:function aH(a,b,c){this.a=a
this.b=b
this.c=c},
aM:function aM(a,b,c){this.a=a
this.b=b
this.$ti=c},
eh(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.aQ(b,c,B.a.aW(a.byteLength,s))
return J.iw(B.j.gbf(a),a.byteOffset+b*s,(c-b)*s)},
h8(a,b,c){var s=a.BYTES_PER_ELEMENT,r=(A.aQ(b,c,B.a.aW(a.byteLength,s))-b)*s
if(B.a.N(r,4)!==0)throw A.a(A.L("The number of bytes to view must be a multiple of 4",null))
return J.iu(B.i.gbf(a),a.byteOffset+b*s,B.a.A(r,4))},
cF(a,b,c){var s=a.BYTES_PER_ELEMENT,r=(A.aQ(b,c,B.a.aW(a.byteLength,s))-b)*s
if(B.a.N(r,8)!==0)throw A.a(A.L("The number of bytes to view must be a multiple of 8",null))
return J.iv(B.f.gbf(a),a.byteOffset+b*s,B.a.A(r,8))},
i7(a){return v.mangledGlobalNames[a]},
l2(a){throw A.E(A.hc(a),new Error())},
l4(){throw A.E(A.j2(""),new Error())},
l3(){throw A.E(A.hc(""),new Error())},
iZ(a,b,c,d,e,f){var s=a[b](c)
return s},
iY(a,b){return a[b]},
fW(a){var s,r
A:{if(a==null){s=null
break A}if(t.A.b(a)){s=a
break A}if(t.q.b(a)){s=a
break A}if(typeof a=="string"){s=a
break A}if(A.f_(a)){s=a
break A}if(typeof a=="number"){s=a
break A}if(t.j.b(a)){s=[]
for(r=J.W(a);r.l();)s.push(A.fW(r.gm()))
break A}if(t.eO.b(a)){s=A.kn(a)
break A}s=A.J(A.L("Cannot send "+J.h1(a).i(0),null))}return s},
kn(a){var s,r,q={}
for(s=a.gaP(),s=s.gn(s);s.l();){r=s.gm()
q[A.fL(r.a)]=A.fW(r.b)}return q},
fq(a){var s,r,q,p,o=null
if(a==null)return o
if(typeof a==="string")return A.fL(a)
if(typeof a==="number")return A.fJ(a)
if(typeof a==="boolean")return A.eV(a)
s=A.fx(a,"Float32Array")
if(s)return t.al.a(a)
s=A.fx(a,"Float64Array")
if(s)return t._.a(a)
if(t.gd.b(a)&&(Array.isArray(a)||a instanceof Array)){s=[]
t.r.a(a)
r=B.d.gn(a)
while(r.l())s.push(A.fq(r.gm()))
return s}A.cr(a)
q=t.r.a(A.iZ($.ir(),"keys",a,o,o,o))
s=A.K(t.N,t.X)
r=J.W(t.dy.b(q)?q:new A.bs(q,A.ak(q).h("bs<1,I>")))
while(r.l()){p=r.gm()
s.p(0,p,A.fq(a[p]))}return s},
kY(){return A.l1()}},B={}
var w=[A,J,B]
var $={}
A.fA.prototype={}
J.p.prototype={
M(a,b){return a===b},
gt(a){return A.bd(a)},
i(a){return"Instance of '"+A.d_(a)+"'"},
gu(a){return A.am(A.fM(this))}}
J.cN.prototype={
i(a){return String(a)},
gt(a){return a?519018:218159},
gu(a){return A.am(t.y)},
$ir:1}
J.bI.prototype={
M(a,b){return null==b},
i(a){return"null"},
gt(a){return 0},
$ir:1,
$iD:1}
J.bJ.prototype={$iu:1}
J.ar.prototype={
gt(a){return 0},
gu(a){return B.X},
i(a){return String(a)}}
J.cZ.prototype={}
J.bj.prototype={}
J.ab.prototype={
i(a){var s=a[$.i9()]
if(s==null)s=a[$.fX()]
if(s==null)return this.cG(a)
return"JavaScript function for "+J.aE(s)}}
J.aK.prototype={
gt(a){return 0},
i(a){return String(a)}}
J.aL.prototype={
gt(a){return 0},
i(a){return String(a)}}
J.h.prototype={
v(a,b){a.$flags&1&&A.i(a,29)
a.push(b)},
dA(a,b){var s
a.$flags&1&&A.i(a,"addAll",2)
if(Array.isArray(b)){this.cL(a,b)
return}for(s=J.W(b);s.l();)a.push(s.gm())},
cL(a,b){var s,r=b.length
if(r===0)return
if(a===b)throw A.a(A.a6(a))
for(s=0;s<r;++s)a.push(b[s])},
a5(a){a.$flags&1&&A.i(a,"clear","clear")
a.length=0},
a6(a,b){var s,r=A.M(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)r[s]=A.l(a[s])
return r.join(b)},
cz(a,b){return A.c1(a,0,A.dr(b,"count",t.S),A.ak(a).c)},
K(a,b){return A.c1(a,b,null,A.ak(a).c)},
ak(a,b,c){var s,r,q=a.length
for(s=b,r=0;r<q;++r){s=c.$2(s,a[r])
if(a.length!==q)throw A.a(A.a6(a))}return s},
al(a,b,c){return this.ak(a,b,c,t.z)},
I(a,b){return a[b]},
gD(a){if(a.length>0)return a[0]
throw A.a(A.a1())},
gdX(a){var s=a.length
if(s>0)return a[s-1]
throw A.a(A.a1())},
J(a,b,c,d,e){var s,r,q,p,o
a.$flags&2&&A.i(a,5)
A.aQ(b,c,a.length)
s=c-b
if(s===0)return
A.Y(e,"skipCount")
if(t.j.b(d)){r=d
q=e}else{r=J.fr(d,e).aV(0,!1)
q=0}p=J.R(r)
if(q+s>p.gk(r))throw A.a(A.ha())
if(q<b)for(o=s-1;o>=0;--o)a[b+o]=p.j(r,q+o)
else for(o=0;o<s;++o)a[b+o]=p.j(r,q+o)},
cE(a,b){var s,r,q,p,o
a.$flags&2&&A.i(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.k6()
if(s===2){r=a[0]
q=a[1]
if(b.$2(r,q)>0){a[0]=q
a[1]=r}return}p=0
if(A.ak(a).c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.bo(b,2))
if(p>0)this.dn(a,p)},
bx(a){return this.cE(a,null)},
dn(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
bg(a,b){var s
for(s=0;s<a.length;++s)if(J.bq(a[s],b))return!0
return!1},
gF(a){return a.length===0},
i(a){return A.fw(a,"[","]")},
gn(a){return new J.cu(a,a.length,A.ak(a).h("cu<1>"))},
gt(a){return A.bd(a)},
gk(a){return a.length},
sk(a,b){a.$flags&1&&A.i(a,"set length","change the length of")
if(b<0)throw A.a(A.Q(b,0,null,"newLength",null))
if(b>a.length)A.ak(a).c.a(null)
a.length=b},
j(a,b){if(!(b>=0&&b<a.length))throw A.a(A.fS(a,b))
return a[b]},
p(a,b,c){a.$flags&2&&A.i(a)
if(!(b>=0&&b<a.length))throw A.a(A.fS(a,b))
a[b]=c},
gu(a){return A.am(A.ak(a))},
$ie:1,
$id:1}
J.cM.prototype={
ed(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.d_(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.dT.prototype={}
J.cu.prototype={
gm(){var s=this.d
return s==null?this.$ti.c.a(s):s},
l(){var s,r=this,q=r.a,p=q.length
if(r.b!==p)throw A.a(A.N(q))
s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0}}
J.b5.prototype={
S(a,b){var s
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gaS(b)
if(this.gaS(a)===s)return 0
if(this.gaS(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gaS(a){return a===0?1/a<0:a<0},
Z(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.a(A.ai(""+a+".toInt()"))},
W(a){var s,r
if(a>=0){if(a<=2147483647){s=a|0
return a===s?s:s+1}}else if(a>=-2147483648)return a|0
r=Math.ceil(a)
if(isFinite(r))return r
throw A.a(A.ai(""+a+".ceil()"))},
aj(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.a(A.ai(""+a+".floor()"))},
e7(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.a(A.ai(""+a+".round()"))},
af(a,b,c){if(B.a.S(b,c)>0)throw A.a(A.fP(b))
if(this.S(a,b)<0)return b
if(this.S(a,c)>0)return c
return a},
cA(a,b){var s
if(b>20)throw A.a(A.Q(b,0,20,"fractionDigits",null))
s=a.toFixed(b)
if(a===0&&this.gaS(a))return"-"+s
return s},
i(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gt(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
N(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
aW(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.c4(a,b)},
A(a,b){return(a|0)===a?a/b|0:this.c4(a,b)},
c4(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.a(A.ai("Result of truncating division is "+A.l(s)+": "+A.l(a)+" ~/ "+b))},
bv(a,b){if(b<0)throw A.a(A.fP(b))
return b>31?0:a<<b>>>0},
be(a,b){var s
if(a>0)s=this.c2(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
dv(a,b){if(0>b)throw A.a(A.fP(b))
return this.c2(a,b)},
c2(a,b){return b>31?0:a>>>b},
gu(a){return A.am(t.n)},
$iq:1,
$iao:1}
J.bH.prototype={
gu(a){return A.am(t.S)},
$ir:1,
$ib:1}
J.cO.prototype={
gu(a){return A.am(t.V)},
$ir:1}
J.aJ.prototype={
dK(a,b){var s=b.length,r=a.length
if(s>r)return!1
return b===this.U(a,r-s)},
E(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
H(a,b,c){return a.substring(b,A.aQ(b,c,a.length))},
U(a,b){return this.H(a,b,null)},
ec(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(p.charCodeAt(0)===133){s=J.j_(p,1)
if(s===o)return""}else s=0
r=o-1
q=p.charCodeAt(r)===133?J.j0(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
bs(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.a(B.B)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
e0(a,b,c){var s=b-a.length
if(s<=0)return a
return this.bs(c,s)+a},
dR(a,b){var s=a.indexOf(b,0)
return s},
bj(a,b){var s=a.length,r=b.length
if(s+r>s)s-=r
return a.lastIndexOf(b,s)},
S(a,b){var s
if(a===b)s=0
else s=a<b?-1:1
return s},
i(a){return a},
gt(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gu(a){return A.am(t.N)},
gk(a){return a.length},
$ir:1,
$iI:1}
A.ax.prototype={
gn(a){return new A.cy(J.W(this.gR()),A.t(this).h("cy<1,2>"))},
gk(a){return J.aD(this.gR())},
gF(a){return J.iA(this.gR())},
K(a,b){var s=A.t(this)
return A.h6(J.fr(this.gR(),b),s.c,s.y[1])},
I(a,b){return A.t(this).y[1].a(J.h0(this.gR(),b))},
gD(a){return A.t(this).y[1].a(J.iz(this.gR()))},
i(a){return J.aE(this.gR())}}
A.cy.prototype={
l(){return this.a.l()},
gm(){return this.$ti.y[1].a(this.a.gm())}}
A.aF.prototype={
gR(){return this.a}}
A.cb.prototype={$ie:1}
A.c8.prototype={
j(a,b){return this.$ti.y[1].a(J.aZ(this.a,b))},
p(a,b,c){J.it(this.a,b,this.$ti.c.a(c))},
sk(a,b){J.iB(this.a,b)},
v(a,b){J.h_(this.a,this.$ti.c.a(b))},
J(a,b,c,d,e){var s=this.$ti
J.iD(this.a,b,c,A.h6(d,s.y[1],s.c),e)},
G(a,b,c,d){return this.J(0,b,c,d,0)},
$ie:1,
$id:1}
A.bs.prototype={
gR(){return this.a}}
A.bL.prototype={
i(a){return"LateInitializationError: "+this.a}}
A.e.prototype={}
A.as.prototype={
gn(a){var s=this
return new A.b7(s,s.gk(s),A.t(s).h("b7<as.E>"))},
gF(a){return this.gk(this)===0},
gD(a){if(this.gk(this)===0)throw A.a(A.a1())
return this.I(0,0)},
K(a,b){return A.c1(this,b,null,A.t(this).h("as.E"))}}
A.c0.prototype={
gcY(){var s=J.aD(this.a),r=this.c
if(r==null||r>s)return s
return r},
gdw(){var s=J.aD(this.a),r=this.b
if(r>s)return s
return r},
gk(a){var s,r=J.aD(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
I(a,b){var s=this,r=s.gdw()+b
if(b<0||r>=s.gcY())throw A.a(A.b4(b,s.gk(0),s,null,"index"))
return J.h0(s.a,r)},
K(a,b){var s,r,q=this
A.Y(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.by(q.$ti.h("by<1>"))
return A.c1(q.a,s,r,q.$ti.c)},
aV(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.R(n),l=m.gk(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.fz(0,n):J.fy(0,n)}r=A.M(s,m.I(n,o),b,p.$ti.c)
for(q=1;q<s;++q){r[q]=m.I(n,o+q)
if(m.gk(n)<l)throw A.a(A.a6(p))}return r}}
A.b7.prototype={
gm(){var s=this.d
return s==null?this.$ti.c.a(s):s},
l(){var s,r=this,q=r.a,p=J.R(q),o=p.gk(q)
if(r.b!==o)throw A.a(A.a6(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.I(q,s);++r.c
return!0}}
A.aN.prototype={
gn(a){var s=this.a
return new A.cS(s.gn(s),this.b,A.t(this).h("cS<1,2>"))},
gk(a){var s=this.a
return s.gk(s)},
gF(a){var s=this.a
return s.gF(s)},
gD(a){var s=this.a
return this.b.$1(s.gD(s))},
I(a,b){var s=this.a
return this.b.$1(s.I(s,b))}}
A.bx.prototype={$ie:1}
A.cS.prototype={
l(){var s=this,r=s.b
if(r.l()){s.a=s.c.$1(r.gm())
return!0}s.a=null
return!1},
gm(){var s=this.a
return s==null?this.$ti.y[1].a(s):s}}
A.c5.prototype={
gn(a){return new A.d8(J.W(this.a),this.b)}}
A.d8.prototype={
l(){var s,r
for(s=this.a,r=this.b;s.l();)if(r.$1(s.gm()))return!0
return!1},
gm(){return this.a.gm()}}
A.af.prototype={
K(a,b){A.dx(b,"count")
A.Y(b,"count")
return new A.af(this.a,this.b+b,A.t(this).h("af<1>"))},
gn(a){var s=this.a
return new A.d3(s.gn(s),this.b)}}
A.b_.prototype={
gk(a){var s=this.a,r=s.gk(s)-this.b
if(r>=0)return r
return 0},
K(a,b){A.dx(b,"count")
A.Y(b,"count")
return new A.b_(this.a,this.b+b,this.$ti)},
$ie:1}
A.d3.prototype={
l(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.l()
this.b=0
return s.l()},
gm(){return this.a.gm()}}
A.by.prototype={
gn(a){return B.u},
gF(a){return!0},
gk(a){return 0},
gD(a){throw A.a(A.a1())},
I(a,b){throw A.a(A.Q(b,0,0,"index",null))},
K(a,b){A.Y(b,"count")
return this},
aV(a,b){var s=this.$ti.c
return b?J.fz(0,s):J.fy(0,s)}}
A.cC.prototype={
l(){return!1},
gm(){throw A.a(A.a1())}}
A.bA.prototype={
sk(a,b){throw A.a(A.ai("Cannot change the length of a fixed-length list"))},
v(a,b){throw A.a(A.ai("Cannot add to a fixed-length list"))}}
A.cq.prototype={}
A.bw.prototype={
i(a){return A.fC(this)},
gaP(){return new A.bk(this.dL(),A.t(this).h("bk<P<1,2>>"))},
dL(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$gaP(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gdW(),o=o.gn(o),n=A.t(s).h("P<1,2>")
case 2:if(!o.l()){r=3
break}m=o.gm()
r=4
return a.b=new A.P(m,s.j(0,m),n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
$iO:1}
A.bC.prototype={
aB(){var s=this,r=s.$map
if(r==null){r=new A.bK(s.$ti.h("bK<1,2>"))
A.i_(s.a,r)
s.$map=r}return r},
j(a,b){return this.aB().j(0,b)},
bh(a,b){this.aB().bh(0,b)},
gdW(){var s=this.aB()
return new A.a2(s,A.t(s).h("a2<1>"))},
gk(a){return this.aB().a}}
A.e3.prototype={
$0(){return B.c.aj(1000*this.a.now())},
$S:7}
A.bY.prototype={}
A.ef.prototype={
L(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.bU.prototype={
i(a){return"Null check operator used on a null value"}}
A.cP.prototype={
i(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.d6.prototype={
i(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.e2.prototype={
i(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.bz.prototype={}
A.ck.prototype={
i(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$ia4:1}
A.aG.prototype={
i(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.i8(r==null?"unknown":r)+"'"},
gu(a){var s=A.fR(this)
return A.am(s==null?A.an(this):s)},
gee(){return this},
$C:"$1",
$R:1,
$D:null}
A.dI.prototype={$C:"$0",$R:0}
A.dJ.prototype={$C:"$2",$R:2}
A.ee.prototype={}
A.e7.prototype={
i(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.i8(s)+"'"}}
A.br.prototype={
M(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.br))return!1
return this.$_target===b.$_target&&this.a===b.a},
gt(a){return(A.i2(this.a)^A.bd(this.$_target))>>>0},
i(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.d_(this.a)+"'")}}
A.d0.prototype={
i(a){return"RuntimeError: "+this.a}}
A.ac.prototype={
gk(a){return this.a},
gaP(){return new A.ad(this,A.t(this).h("ad<1,2>"))},
ci(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.dT(a)},
dT(a){var s=this.d
if(s==null)return!1
return this.am(this.bQ(s,a),a)>=0},
j(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.dU(b)},
dU(a){var s,r,q=this.d
if(q==null)return null
s=this.bQ(q,a)
r=this.am(s,a)
if(r<0)return null
return s[r].b},
p(a,b,c){var s,r,q,p,o,n,m=this
if(typeof b=="string"){s=m.b
m.bA(s==null?m.b=m.b5():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=m.c
m.bA(r==null?m.c=m.b5():r,b,c)}else{q=m.d
if(q==null)q=m.d=m.b5()
p=m.aR(b)
o=q[p]
if(o==null)q[p]=[m.b6(b,c)]
else{n=m.am(o,b)
if(n>=0)o[n].b=c
else o.push(m.b6(b,c))}}},
e1(a,b){var s,r,q=this
if(q.ci(a)){s=q.j(0,a)
return s==null?A.t(q).y[1].a(s):s}r=b.$0()
q.p(0,a,r)
return r},
O(a,b){var s=this
if(typeof b=="string")return s.bY(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.bY(s.c,b)
else return s.dV(b)},
dV(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.aR(a)
r=n[s]
q=o.am(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.c7(p)
if(r.length===0)delete n[s]
return p.b},
a5(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.b4()}},
bh(a,b){var s=this,r=s.e,q=s.r
while(r!=null){b.$2(r.a,r.b)
if(q!==s.r)throw A.a(A.a6(s))
r=r.c}},
bA(a,b,c){var s=a[b]
if(s==null)a[b]=this.b6(b,c)
else s.b=c},
bY(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.c7(s)
delete a[b]
return s.b},
b4(){this.r=this.r+1&1073741823},
b6(a,b){var s,r=this,q=new A.dU(a,b)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.d=s
r.f=s.c=q}++r.a
r.b4()
return q},
c7(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.b4()},
aR(a){return J.dv(a)&1073741823},
bQ(a,b){return a[this.aR(b)]},
am(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.bq(a[r].a,b))return r
return-1},
i(a){return A.fC(this)},
b5(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s}}
A.dU.prototype={}
A.a2.prototype={
gk(a){return this.a.a},
gF(a){return this.a.a===0},
gn(a){var s=this.a
return new A.bM(s,s.r,s.e)}}
A.bM.prototype={
gm(){return this.d},
l(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.a(A.a6(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}}}
A.bN.prototype={
gk(a){return this.a.a},
gF(a){return this.a.a===0},
gn(a){var s=this.a
return new A.a8(s,s.r,s.e)}}
A.a8.prototype={
gm(){return this.d},
l(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.a(A.a6(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}}}
A.ad.prototype={
gk(a){return this.a.a},
gF(a){return this.a.a===0},
gn(a){var s=this.a
return new A.cQ(s,s.r,s.e,this.$ti.h("cQ<1,2>"))}}
A.cQ.prototype={
gm(){var s=this.d
s.toString
return s},
l(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.a(A.a6(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.P(s.a,s.b,r.$ti.h("P<1,2>"))
r.c=s.c
return!0}}}
A.bK.prototype={
aR(a){return A.kI(a)&1073741823},
am(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.bq(a[r].a,b))return r
return-1}}
A.f7.prototype={
$1(a){return this.a(a)},
$S:24}
A.f8.prototype={
$2(a,b){return this.a(a,b)},
$S:12}
A.f9.prototype={
$1(a){return this.a(a)},
$S:14}
A.dS.prototype={
i(a){return"RegExp/"+this.a+"/"+this.b.flags},
dO(a){var s=this.b.exec(a)
if(s==null)return null
return new A.eK(s)}}
A.eK.prototype={}
A.bb.prototype={
gu(a){return B.Q},
cd(a,b,c){A.aT(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
cc(a,b,c){A.aT(a,b,c)
if(c==null)c=B.a.A(a.byteLength-b,4)
return new Int32Array(a,b,c)},
ca(a,b,c){A.aT(a,b,c)
if(c==null)c=B.a.A(a.byteLength-b,4)
return new Float32Array(a,b,c)},
cb(a,b,c){A.aT(a,b,c)
if(c==null)c=B.a.A(a.byteLength-b,8)
return new Float64Array(a,b,c)},
$ir:1}
A.ba.prototype={$iba:1}
A.bR.prototype={
gbf(a){if(((a.$flags|0)&2)!==0)return new A.eQ(a.buffer)
else return a.buffer},
geh(a){return a.BYTES_PER_ELEMENT},
d3(a,b,c,d){var s=A.Q(b,0,c,d,null)
throw A.a(s)},
bE(a,b,c,d){if(b>>>0!==b||b>c)this.d3(a,b,c,d)},
$iC:1}
A.eQ.prototype={
cd(a,b,c){var s=A.he(this.a,b,c)
s.$flags=3
return s},
cc(a,b,c){var s=A.ja(this.a,b,c)
s.$flags=3
return s},
ca(a,b,c){var s=A.j8(this.a,b,c)
s.$flags=3
return s},
cb(a,b,c){var s=A.j9(this.a,b,c)
s.$flags=3
return s}}
A.cT.prototype={
gu(a){return B.R},
$ir:1}
A.bc.prototype={
gk(a){return a.length},
c1(a,b,c,d,e){var s,r,q=a.length
this.bE(a,b,q,"start")
this.bE(a,c,q,"end")
if(b>c)throw A.a(A.Q(b,0,c,null,null))
s=c-b
if(e<0)throw A.a(A.L(e,null))
r=d.length
if(r-e<s)throw A.a(A.c_("Not enough elements"))
if(e!==0||r!==s)d=d.subarray(e,e+s)
a.set(d,b)},
$iS:1}
A.at.prototype={
j(a,b){A.al(b,a,a.length)
return a[b]},
p(a,b,c){a.$flags&2&&A.i(a)
A.al(b,a,a.length)
a[b]=c},
J(a,b,c,d,e){a.$flags&2&&A.i(a,5)
if(t.d4.b(d)){this.c1(a,b,c,d,e)
return}this.bz(a,b,c,d,e)},
G(a,b,c,d){return this.J(a,b,c,d,0)},
$ie:1,
$id:1}
A.T.prototype={
p(a,b,c){a.$flags&2&&A.i(a)
A.al(b,a,a.length)
a[b]=c},
J(a,b,c,d,e){a.$flags&2&&A.i(a,5)
if(t.eB.b(d)){this.c1(a,b,c,d,e)
return}this.bz(a,b,c,d,e)},
G(a,b,c,d){return this.J(a,b,c,d,0)},
$ie:1,
$id:1}
A.aO.prototype={
gu(a){return B.S},
by(a,b,c){return new Float32Array(a.subarray(b,A.hH(b,c,a.length)))},
$ir:1,
$iaO:1,
$icE:1}
A.aP.prototype={
gu(a){return B.T},
by(a,b,c){return new Float64Array(a.subarray(b,A.hH(b,c,a.length)))},
$ir:1,
$iaP:1,
$ibB:1}
A.cU.prototype={
gu(a){return B.U},
j(a,b){A.al(b,a,a.length)
return a[b]},
$ir:1}
A.bQ.prototype={
gu(a){return B.V},
j(a,b){A.al(b,a,a.length)
return a[b]},
$ir:1,
$ifv:1}
A.cV.prototype={
gu(a){return B.W},
j(a,b){A.al(b,a,a.length)
return a[b]},
$ir:1}
A.cW.prototype={
gu(a){return B.Y},
j(a,b){A.al(b,a,a.length)
return a[b]},
$ir:1}
A.cX.prototype={
gu(a){return B.Z},
j(a,b){A.al(b,a,a.length)
return a[b]},
$ir:1}
A.bS.prototype={
gu(a){return B.a_},
gk(a){return a.length},
j(a,b){A.al(b,a,a.length)
return a[b]},
$ir:1}
A.bT.prototype={
gu(a){return B.a0},
gk(a){return a.length},
j(a,b){A.al(b,a,a.length)
return a[b]},
$ir:1,
$ic3:1}
A.ce.prototype={}
A.cf.prototype={}
A.cg.prototype={}
A.ch.prototype={}
A.a3.prototype={
h(a){return A.eP(v.typeUniverse,this,a)},
P(a){return A.jL(v.typeUniverse,this,a)}}
A.di.prototype={}
A.dq.prototype={
i(a){return A.V(this.a,null)}}
A.dh.prototype={
i(a){return this.a}}
A.cm.prototype={$iag:1}
A.em.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:5}
A.el.prototype={
$1(a){var s,r
this.a.a=a
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:11}
A.en.prototype={
$0(){this.a.$0()},
$S:1}
A.eo.prototype={
$0(){this.a.$0()},
$S:1}
A.eM.prototype={
cJ(a,b){if(self.setTimeout!=null)self.setTimeout(A.bo(new A.eN(this,b),0),a)
else throw A.a(A.ai("`setTimeout()` not found."))}}
A.eN.prototype={
$0(){this.b.$0()},
$S:0}
A.d9.prototype={
ag(a){var s,r=this
if(a==null)a=r.$ti.c.a(a)
if(!r.b)r.a.a8(a)
else{s=r.a
if(r.$ti.h("G<1>").b(a))s.bD(a)
else s.bK(a)}},
ah(a,b){var s
if(b==null)b=A.dy(a)
s=this.a
if(this.b)s.av(new A.X(a,b))
else s.b_(new A.X(a,b))}}
A.eW.prototype={
$1(a){return this.a.$2(0,a)},
$S:2}
A.eX.prototype={
$2(a,b){this.a.$2(1,new A.bz(a,b))},
$S:25}
A.f2.prototype={
$2(a,b){this.a(a,b)},
$S:32}
A.dp.prototype={
gm(){return this.b},
dq(a,b){var s,r,q
a=a
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
l(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.l()){o.b=s.gm()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.dq(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.hv
return!1}o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.hv
throw n
return!1}o.a=p.pop()
m=1
continue}throw A.a(A.c_("sync*"))}return!1},
eg(a){var s,r,q=this
if(a instanceof A.bk){s=a.a()
r=q.e
if(r==null)r=q.e=[]
r.push(q.a)
q.a=s
return 2}else{q.d=J.W(a)
return 2}}}
A.bk.prototype={
gn(a){return new A.dp(this.a())}}
A.X.prototype={
i(a){return A.l(this.a)},
$iv:1,
ga7(){return this.b}}
A.aw.prototype={}
A.c7.prototype={
b7(){},
b8(){}}
A.db.prototype={
gaD(){return this.c<4},
dm(a){var s=a.CW,r=a.ch
if(s==null)this.d=r
else s.ch=r
if(r==null)this.e=s
else r.CW=s
a.CW=a
a.ch=a},
dz(a,b,c,d){var s,r,q,p,o,n,m,l=this
if((l.c&4)!==0){s=$.m
r=new A.ca(s)
A.i6(r.gd6())
if(c!=null)r.c=s.a4(s,c)
return r}s=$.m
r=d?1:0
q=b!=null?32:0
p=s.aI(s,a)
o=A.ju(s,b)
n=new A.c7(l,p,o,s.a4(s,c==null?A.kG():c),s,r|q,A.t(l).h("c7<1>"))
n.CW=n
n.ch=n
n.ay=l.c&1
m=l.e
l.e=n
n.ch=null
n.CW=m
if(m==null)l.d=n
else m.ch=n
if(l.d===n)A.hU(l.a)
return n},
dg(a){var s,r=this
A.t(r).h("c7<1>").a(a)
if(a.ch===a)return null
s=a.ay
if((s&2)!==0)a.ay=s|4
else{r.dm(a)
if((r.c&2)===0&&r.d==null)r.cO()}return null},
aq(){if((this.c&4)!==0)return new A.av("Cannot add new events after calling close")
return new A.av("Cannot add new events while doing an addStream")},
v(a,b){if(!this.gaD())throw A.a(this.aq())
this.aM(b)},
B(){var s,r,q=this
if((q.c&4)!==0){s=q.r
s.toString
return s}if(!q.gaD())throw A.a(q.aq())
q.c|=4
r=q.r
if(r==null)r=q.r=new A.o($.m,t.D)
q.bc()
return r},
cO(){if((this.c&4)!==0){var s=this.r
if((s.a&30)===0)s.a8(null)}A.hU(this.b)}}
A.c6.prototype={
aM(a){var s
for(s=this.d;s!=null;s=s.ch)s.aY(new A.df(a))},
bd(a,b){var s
for(s=this.d;s!=null;s=s.ch)s.aY(new A.eu(a,b))},
bc(){var s=this.d
if(s!=null)for(;s!=null;s=s.ch)s.aY(B.C)
else this.r.a8(null)}}
A.dP.prototype={
$0(){this.c.a(null)
this.b.bJ(null)},
$S:0}
A.dd.prototype={
ah(a,b){var s=this.a
if((s.a&30)!==0)throw A.a(A.c_("Future already completed"))
s.b_(A.hN(a,b))},
cg(a){return this.ah(a,null)}}
A.aj.prototype={
ag(a){var s=this.a
if((s.a&30)!==0)throw A.a(A.c_("Future already completed"))
s.a8(a)},
cf(){return this.ag(null)}}
A.az.prototype={
e_(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.aL(s,this.d,a.a)},
dQ(a){var s,r=this.e,q=null,p=a.a,o=this.b.b
if(t.Q.b(r))q=o.c0(o,r,p,a.b)
else q=o.aL(o,r,p)
try{p=q
return p}catch(s){if(t.eK.b(A.aa(s))){if((this.c&1)!==0)throw A.a(A.L("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.a(A.L("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.o.prototype={
bp(a,b,c){var s,r=$.m
if(r===B.h){if(!t.Q.b(b)&&!t.x.b(b))throw A.a(A.dw(b,"onError",u.c))}else{a=r.aI(r,a)
b=A.kp(b,r)}s=new A.o(r,c.h("o<0>"))
this.ar(new A.az(s,3,a,b,this.$ti.h("@<1>").P(c).h("az<1,2>")))
return s},
c5(a,b,c){var s=new A.o($.m,c.h("o<0>"))
this.ar(new A.az(s,19,a,b,this.$ti.h("@<1>").P(c).h("az<1,2>")))
return s},
d2(){var s,r
if(((this.a|=1)&4)!==0){s=this
do s=s.c
while(r=s.a,(r&4)!==0)
s.a=r|1}},
cB(a){var s=this.$ti,r=$.m,q=new A.o(r,s)
if(r!==B.h)a=r.a4(r,a)
this.ar(new A.az(q,8,a,null,s.h("az<1,1>")))
return q},
du(a){this.a=this.a&1|16
this.c=a},
au(a){this.a=a.a&30|this.a&1
this.c=a.c},
ar(a){var s=this,r=s.a
if(r<=3){a.a=s.c
s.c=a}else{if((r&4)!==0){r=s.c
if((r.a&24)===0){r.ar(a)
return}s.au(r)}r=s.b
r.ae(r,new A.ex(s,a))}},
bV(a){var s,r,q,p,o,n=this,m={}
m.a=a
if(a==null)return
s=n.a
if(s<=3){r=n.c
n.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){s=n.c
if((s.a&24)===0){s.bV(a)
return}n.au(s)}m.a=n.aJ(a)
s=n.b
s.ae(s,new A.eB(m,n))}},
ad(){var s=this.c
this.c=null
return this.aJ(s)},
aJ(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
bJ(a){var s=this,r=s.ad()
s.a=8
s.c=a
A.aR(s,r)},
bK(a){var s=this,r=s.ad()
s.a=8
s.c=a
A.aR(s,r)},
cS(a){var s=this.ad()
this.au(a)
A.aR(this,s)},
av(a){var s=this.ad()
this.du(a)
A.aR(this,s)},
cR(a,b){this.av(new A.X(a,b))},
a8(a){if(this.$ti.h("G<1>").b(a)){this.bD(a)
return}this.cM(a)},
cM(a){var s
this.a^=2
s=this.b
s.ae(s,new A.ez(this,a))},
bD(a){A.fF(a,this,!1)
return},
b_(a){var s
this.a^=2
s=this.b
s.ae(s,new A.ey(this,a))},
$iG:1}
A.ex.prototype={
$0(){A.aR(this.a,this.b)},
$S:0}
A.eB.prototype={
$0(){A.aR(this.b,this.a.a)},
$S:0}
A.eA.prototype={
$0(){A.fF(this.a.a,this.b,!0)},
$S:0}
A.ez.prototype={
$0(){this.a.bK(this.b)},
$S:0}
A.ey.prototype={
$0(){this.a.av(this.b)},
$S:0}
A.eE.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
p=q.b.b
j=p.bb(p,q.d)}catch(o){s=A.aa(o)
r=A.a9(o)
if(k.c&&k.b.a.c.a===s){q=k.a
q.c=k.b.a.c}else{q=s
p=r
if(p==null)p=A.dy(q)
n=k.a
n.c=new A.X(q,p)
q=n}q.b=!0
return}if(j instanceof A.o&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=j.c
q.b=!0}return}if(j instanceof A.o){m=k.b.a
l=new A.o(m.b,m.$ti)
j.bp(new A.eF(l,m),new A.eG(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.eF.prototype={
$1(a){this.a.cS(this.b)},
$S:5}
A.eG.prototype={
$2(a,b){this.a.av(new A.X(a,b))},
$S:10}
A.eD.prototype={
$0(){var s,r,q,p,o,n
try{q=this.a
p=q.a
o=p.b.b
q.c=o.aL(o,p.d,this.b)}catch(n){s=A.aa(n)
r=A.a9(n)
q=s
p=r
if(p==null)p=A.dy(q)
o=this.a
o.c=new A.X(q,p)
o.b=!0}},
$S:0}
A.eC.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=l.a.a.c
p=l.b
if(p.a.e_(s)&&p.a.e!=null){p.c=p.a.dQ(s)
p.b=!1}}catch(o){r=A.aa(o)
q=A.a9(o)
p=l.a.a.c
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.dy(p)
m=l.b
m.c=new A.X(p,n)
p=m}p.b=!0}},
$S:0}
A.da.prototype={}
A.bh.prototype={
gk(a){var s={},r=new A.o($.m,t.fJ)
s.a=0
this.cr(new A.e8(s,this),!0,new A.e9(s,r),r.gcQ())
return r}}
A.e8.prototype={
$1(a){++this.a.a},
$S(){return this.b.$ti.h("~(1)")}}
A.e9.prototype={
$0(){this.b.bJ(this.a.a)},
$S:0}
A.c9.prototype={
gt(a){return(A.bd(this.a)^892482866)>>>0},
M(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.aw&&b.a===this.a}}
A.de.prototype={
bU(){return this.w.dg(this)},
b7(){},
b8(){}}
A.dc.prototype={
bC(){var s,r=this,q=r.e|=8
if((q&128)!==0){s=r.r
if(s.a===1)s.a=3}if((q&64)===0)r.r=null
r.f=r.bU()},
b7(){},
b8(){},
bU(){return null},
aY(a){var s,r,q=this,p=q.r
if(p==null)p=q.r=new A.dk()
s=p.c
if(s==null)p.b=p.c=a
else{s.san(a)
p.c=a}r=q.e
if((r&128)===0){r|=128
q.e=r
if(r<256)p.bu(q)}},
aM(a){var s=this,r=s.e
s.e=r|64
s.d.cw(s.a,a)
s.e&=4294967231
s.bF((r&4)!==0)},
bd(a,b){var s=this,r=s.e,q=new A.er(s,a,b)
if((r&1)!==0){s.e=r|16
s.bC()
q.$0()}else{q.$0()
s.bF((r&4)!==0)}},
bc(){this.bC()
this.e|=16
new A.eq(this).$0()},
bF(a){var s,r,q=this,p=q.e
if((p&128)!==0&&q.r.c==null){p=q.e=p&4294967167
s=!1
if((p&4)!==0)if(p<256){s=q.r
s=s==null?null:s.c==null
s=s!==!1}if(s){p&=4294967291
q.e=p}}for(;;a=r){if((p&8)!==0){q.r=null
return}r=(p&4)!==0
if(a===r)break
q.e=p^64
if(r)q.b7()
else q.b8()
p=q.e&=4294967231}if((p&128)!==0&&p<256)q.r.bu(q)}}
A.er.prototype={
$0(){var s,r,q=this.a,p=q.e
if((p&8)!==0&&(p&16)===0)return
q.e=p|64
s=q.b
p=this.b
r=q.d
if(t.k.b(s))r.ea(s,p,this.c)
else r.cw(s,p)
q.e&=4294967231},
$S:0}
A.eq.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=r|74
s.d.bo(s.c)
s.e&=4294967231},
$S:0}
A.cl.prototype={
cr(a,b,c,d){return this.a.dz(a,d,c,b===!0)},
cq(a){return this.cr(a,null,null,null)}}
A.dg.prototype={
gan(){return this.a},
san(a){return this.a=a}}
A.df.prototype={
bl(a){a.aM(this.b)}}
A.eu.prototype={
bl(a){a.bd(this.b,this.c)}}
A.et.prototype={
bl(a){a.bc()},
gan(){return null},
san(a){throw A.a(A.c_("No events after a done."))}}
A.dk.prototype={
bu(a){var s=this,r=s.a
if(r===1)return
if(r>=1){s.a=1
return}A.i6(new A.eL(s,a))
s.a=1}}
A.eL.prototype={
$0(){var s,r,q=this.a,p=q.a
q.a=0
if(p===3)return
s=q.b
r=s.gan()
q.b=r
if(r==null)q.c=null
s.bl(this.b)},
$S:0}
A.ca.prototype={
d7(){var s,r=this,q=r.a-1
if(q===0){r.a=-1
s=r.c
if(s!=null){r.c=null
r.b.bo(s)}}else r.a=q}}
A.dm.prototype={}
A.ei.prototype={
bo(a){var s,r,q,p,o=this
try{q=o.bb(o,a)
return q}catch(p){s=A.aa(p)
r=A.a9(p)
o.a0(o,s,r)}},
eb(a,b){var s,r,q,p,o=this
try{q=o.aL(o,a,b)
return q}catch(p){s=A.aa(p)
r=A.a9(p)
o.a0(o,s,r)}},
cw(a,b){return this.eb(a,b,t.z)},
e9(a,b,c){var s,r,q,p,o=this
try{q=o.c0(o,a,b,c)
return q}catch(p){s=A.aa(p)
r=A.a9(p)
o.a0(o,s,r)}},
ea(a,b,c){var s=t.z
return this.e9(a,b,c,s,s)},
ce(a,b){return new A.ek(this,this.a4(this,a),b)},
dE(a){return new A.ej(this,this.a4(this,a))},
a0(a,b,c){var s,r,q,p,o,n,m,l=null
if(l==null){A.kq(b,c)
return}s=l.gbq()
r=s.gef()
q=$.m
try{$.m=r
l.dP(s,s.gb9(),a,b,c)
$.m=q}catch(n){p=A.aa(n)
o=A.a9(n)
$.m=q
m=b===p?c:o
r.a0(s,p,m)}},
dt(a,b){var s,r,q=$.m
if(q===a)return b.$0()
s=q
$.m=a
try{q=b.$0()
return q}finally{$.m=s}r=null.gbq()
return null.ei(r,r.gb9(),a,b)},
bb(a,b){return this.dt(a,b,t.z)},
ds(a,b,c){var s,r,q=$.m
if(q===a)return b.$1(c)
s=q
$.m=a
try{q=b.$1(c)
return q}finally{$.m=s}r=null.gbq()
return null.dP(r,r.gb9(),a,b,c)},
aL(a,b,c){var s=t.z
return this.ds(a,b,c,s,s)},
dr(a,b,c,d){var s,r,q=$.m
if(q===a)return b.$2(c,d)
s=q
$.m=a
try{q=b.$2(c,d)
return q}finally{$.m=s}r=null.gbq()
return null.ej(r,r.gb9(),a,b,c,d)},
c0(a,b,c,d){var s=t.z
return this.dr(a,b,c,d,s,s,s)},
dk(a,b){return b},
a4(a,b){return this.dk(a,b,t.z)},
dl(a,b){return b},
aI(a,b){var s=t.z
return this.dl(a,b,s,s)},
dj(a,b){return b},
ba(a,b){var s=t.z
return this.dj(a,b,s,s,s)},
d0(a,b,c){return null},
ae(a,b){A.fO(a,b)
return},
bM(a,b,c){return A.ho(b,B.h!==a?a.ce(c,t.H):c)}}
A.ek.prototype={
$0(){var s=this.a
return s.bb(s,this.b)},
$S(){return this.c.h("0()")}}
A.ej.prototype={
$0(){return this.a.bo(this.b)},
$S:0}
A.f1.prototype={
$0(){A.iQ(this.a,this.b)},
$S:0}
A.cd.prototype={
gn(a){var s=this,r=new A.dj(s,s.r,A.t(s).h("dj<1>"))
r.c=s.e
return r},
gk(a){return this.a},
gF(a){return this.a===0},
bg(a,b){var s
if((b&1073741823)===b){s=this.c
if(s==null)return!1
return s[b]!=null}else return this.cT(b)},
cT(a){var s=this.d
if(s==null)return!1
return this.bP(s[this.bL(a)],a)>=0},
gD(a){var s=this.e
if(s==null)throw A.a(A.c_("No elements"))
return s.a},
v(a,b){var s,r,q=this
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.bH(s==null?q.b=A.fG():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.bH(r==null?q.c=A.fG():r,b)}else return q.cK(b)},
cK(a){var s,r,q=this,p=q.d
if(p==null)p=q.d=A.fG()
s=q.bL(a)
r=p[s]
if(r==null)p[s]=[q.b0(a)]
else{if(q.bP(r,a)>=0)return!1
r.push(q.b0(a))}return!0},
bH(a,b){if(a[b]!=null)return!1
a[b]=this.b0(b)
return!0},
b0(a){var s=this,r=new A.eJ(a)
if(s.e==null)s.e=s.f=r
else s.f=s.f.b=r;++s.a
s.r=s.r+1&1073741823
return r},
bL(a){return J.dv(a)&1073741823},
bP(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.bq(a[r].a,b))return r
return-1}}
A.eJ.prototype={}
A.dj.prototype={
gm(){var s=this.d
return s==null?this.$ti.c.a(s):s},
l(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.a(A.a6(q))
else if(r==null){s.d=null
return!1}else{s.d=r.a
s.c=r.b
return!0}}}
A.k.prototype={
gn(a){return new A.b7(a,this.gk(a),A.an(a).h("b7<k.E>"))},
I(a,b){return this.j(a,b)},
gF(a){return this.gk(a)===0},
gD(a){if(this.gk(a)===0)throw A.a(A.a1())
return this.j(a,0)},
ak(a,b,c){var s,r,q=this.gk(a)
for(s=b,r=0;r<q;++r){s=c.$2(s,this.j(a,r))
if(q!==this.gk(a))throw A.a(A.a6(a))}return s},
al(a,b,c){return this.ak(a,b,c,t.z)},
K(a,b){return A.c1(a,b,null,A.an(a).h("k.E"))},
cz(a,b){return A.c1(a,0,A.dr(b,"count",t.S),A.an(a).h("k.E"))},
v(a,b){var s=this.gk(a)
this.sk(a,s+1)
this.p(a,s,b)},
C(a,b,c,d){var s,r=d==null?A.an(a).h("k.E").a(d):d
A.aQ(b,c,this.gk(a))
for(s=b;s<c;++s)this.p(a,s,r)},
J(a,b,c,d,e){var s,r,q,p,o
A.aQ(b,c,this.gk(a))
s=c-b
if(s===0)return
A.Y(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.fr(d,e).aV(0,!1)
r=0}p=J.R(q)
if(r+s>p.gk(q))throw A.a(A.ha())
if(r<b)for(o=s-1;o>=0;--o)this.p(a,b+o,p.j(q,r+o))
else for(o=0;o<s;++o)this.p(a,b+o,p.j(q,r+o))},
G(a,b,c,d){return this.J(a,b,c,d,0)},
dS(a,b,c){var s
if(c<0)c=0
for(s=c;s<this.gk(a);++s)if(J.bq(this.j(a,s),b))return s
return-1},
bj(a,b){var s,r=this.gk(a)-1
for(s=r;s>=0;--s)if(J.bq(this.j(a,s),b))return s
return-1},
cD(a,b,c){this.G(a,b,b+c.length,c)},
i(a){return A.fw(a,"[","]")},
$ie:1,
$id:1}
A.b9.prototype={
gaP(){var s=A.t(this),r=s.h("a2<1>")
return A.j7(new A.a2(this,r),new A.e_(this),r.h("j.E"),s.h("P<1,2>"))},
e5(a,b){var s,r,q,p,o=this,n=A.t(o),m=A.c([],n.h("h<1>"))
for(s=new A.bM(o,o.r,o.e),n=n.y[1];s.l();){r=s.d
q=o.j(0,r)
if(b.$2(r,q==null?n.a(q):q))m.push(r)}for(n=m.length,p=0;p<m.length;m.length===n||(0,A.N)(m),++p)o.O(0,m[p])},
gk(a){return this.a},
i(a){return A.fC(this)},
$iO:1}
A.e_.prototype={
$1(a){var s=this.a,r=s.j(0,a)
if(r==null)r=A.t(s).y[1].a(r)
return new A.P(a,r,A.t(s).h("P<1,2>"))},
$S(){return A.t(this.a).h("P<1,2>(1)")}}
A.e0.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.l(a)
r.a=(r.a+=s)+": "
s=A.l(b)
r.a+=s},
$S:13}
A.bf.prototype={
gF(a){return this.gk(this)===0},
i(a){return A.fw(this,"{","}")},
K(a,b){return A.hi(this,b,A.t(this).c)},
gD(a){var s=this.gn(this)
if(!s.l())throw A.a(A.a1())
return s.gm()},
I(a,b){var s,r
A.Y(b,"index")
s=this.gn(this)
for(r=b;s.l();){if(r===0)return s.gm();--r}throw A.a(A.b4(b,b-r,this,null,"index"))},
$ie:1}
A.cj.prototype={}
A.eT.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:8}
A.eS.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:8}
A.eR.prototype={
cU(a,b,c,d){var s,r,q,p,o,n,m=this,l=A.aQ(b,c,a.length)
if(b===l)return""
if(a instanceof Uint8Array){s=a
r=s
q=0}else{r=A.jP(a,b,l)
l-=b
q=b
b=0}if(l-b>=15){p=m.a
o=A.jO(p,r,b,l)
if(o!=null){if(!p)return o
if(o.indexOf("\ufffd")<0)return o}}o=m.b1(r,b,l,!0)
p=m.b
if((p&1)!==0){n=A.jQ(p)
m.b=0
throw A.a(A.ft(n,a,q+m.c))}return o},
b1(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.a.A(b+c,2)
r=q.b1(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.b1(a,s,c,d)}return q.dI(a,b,c,d)},
dI(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=65533,j=l.b,i=l.c,h=new A.bi(""),g=b+1,f=a[b]
A:for(s=l.a;;){for(;;g=p){r="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE".charCodeAt(f)&31
i=j<=32?f&61694>>>r:(f&63|i<<6)>>>0
j=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA".charCodeAt(j+r)
if(j===0){q=A.bV(i)
h.a+=q
if(g===c)break A
break}else if((j&1)!==0){if(s)switch(j){case 69:case 67:q=A.bV(k)
h.a+=q
break
case 65:q=A.bV(k)
h.a+=q;--g
break
default:q=A.bV(k)
h.a=(h.a+=q)+q
break}else{l.b=j
l.c=g-1
return""}j=0}if(g===c)break A
p=g+1
f=a[g]}p=g+1
f=a[g]
if(f<128){for(;;){if(!(p<c)){o=c
break}n=p+1
f=a[p]
if(f>=128){o=n-1
p=n
break}p=n}if(o-g<20)for(m=g;m<o;++m){q=A.bV(a[m])
h.a+=q}else{q=A.fE(a,g,o)
h.a+=q}if(o===c)break A
g=p}else g=p}if(d&&j>32)if(s){s=A.bV(k)
h.a+=s}else{l.b=77
l.c=c
return""}l.b=j
l.c=i
s=h.a
return s.charCodeAt(0)==0?s:s}}
A.ap.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.ap&&this.a===b.a},
gt(a){return B.a.gt(this.a)},
S(a,b){return B.a.S(this.a,b.a)},
i(a){var s,r,q,p,o,n=this.a,m=B.a.A(n,36e8),l=n%36e8
if(n<0){m=0-m
n=0-l
s="-"}else{n=l
s=""}r=B.a.A(n,6e7)
n%=6e7
q=r<10?"0":""
p=B.a.A(n,1e6)
o=p<10?"0":""
return s+m+":"+q+r+":"+o+p+"."+B.b.e0(B.a.i(n%1e6),6,"0")}}
A.ev.prototype={
i(a){return this.cZ()}}
A.v.prototype={
ga7(){return A.jd(this)}}
A.cv.prototype={
i(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.dM(s)
return"Assertion failed"}}
A.ag.prototype={}
A.a0.prototype={
gb3(){return"Invalid argument"+(!this.a?"(s)":"")},
gb2(){return""},
i(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.l(p),n=s.gb3()+q+o
if(!s.a)return n
return n+s.gb2()+": "+A.dM(s.gbi())},
gbi(){return this.b}}
A.bX.prototype={
gbi(){return this.b},
gb3(){return"RangeError"},
gb2(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.l(q):""
else if(q==null)s=": Not greater than or equal to "+A.l(r)
else if(q>r)s=": Not in inclusive range "+A.l(r)+".."+A.l(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.l(r)
return s}}
A.cL.prototype={
gbi(){return this.b},
gb3(){return"RangeError"},
gb2(){if(this.b<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gk(a){return this.f}}
A.c4.prototype={
i(a){return"Unsupported operation: "+this.a}}
A.d5.prototype={
i(a){return"UnimplementedError: "+this.a}}
A.av.prototype={
i(a){return"Bad state: "+this.a}}
A.cz.prototype={
i(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.dM(s)+"."}}
A.cY.prototype={
i(a){return"Out of Memory"},
ga7(){return null},
$iv:1}
A.bZ.prototype={
i(a){return"Stack Overflow"},
ga7(){return null},
$iv:1}
A.ew.prototype={
i(a){return"Exception: "+this.a}}
A.dN.prototype={
i(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
if(typeof e=="string"){if(f!=null)s=f<0||f>e.length
else s=!1
if(s)f=null
if(f==null){if(e.length>78)e=B.b.H(e,0,75)+"..."
return g+"\n"+e}for(r=1,q=0,p=!1,o=0;o<f;++o){n=e.charCodeAt(o)
if(n===10){if(q!==o||!p)++r
q=o+1
p=!1}else if(n===13){++r
q=o+1
p=!0}}g=r>1?g+(" (at line "+r+", character "+(f-q+1)+")\n"):g+(" (at character "+(f+1)+")\n")
m=e.length
for(o=f;o<m;++o){n=e.charCodeAt(o)
if(n===10||n===13){m=o
break}}l=""
if(m-q>78){k="..."
if(f-q<75){j=q+75
i=q}else{if(m-f<75){i=m-75
j=m
k=""}else{i=f-36
j=f+36}l="..."}}else{j=m
i=q
k=""}return g+l+B.b.H(e,i,j)+k+"\n"+B.b.bs(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.l(f)+")"):g}}
A.j.prototype={
ak(a,b,c){var s,r
for(s=this.gn(this),r=b;s.l();)r=c.$2(r,s.gm())
return r},
al(a,b,c){return this.ak(0,b,c,t.z)},
aV(a,b){var s=A.t(this).h("j.E")
if(b)s=A.bO(this,s)
else{s=A.bO(this,s)
s.$flags=1
s=s}return s},
gk(a){var s,r=this.gn(this)
for(s=0;r.l();)++s
return s},
gF(a){return!this.gn(this).l()},
K(a,b){return A.hi(this,b,A.t(this).h("j.E"))},
gD(a){var s=this.gn(this)
if(!s.l())throw A.a(A.a1())
return s.gm()},
I(a,b){var s,r
A.Y(b,"index")
s=this.gn(this)
for(r=b;s.l();){if(r===0)return s.gm();--r}throw A.a(A.b4(b,b-r,this,null,"index"))},
i(a){return A.iV(this,"(",")")}}
A.P.prototype={
i(a){return"MapEntry("+A.l(this.a)+": "+A.l(this.b)+")"}}
A.D.prototype={
gt(a){return A.f.prototype.gt.call(this,0)},
i(a){return"null"}}
A.f.prototype={$if:1,
M(a,b){return this===b},
gt(a){return A.bd(this)},
i(a){return"Instance of '"+A.d_(this)+"'"},
gu(a){return A.kP(this)},
toString(){return this.i(this)}}
A.dn.prototype={
i(a){return""},
$ia4:1}
A.bg.prototype={
gck(){var s=this.gcm()
if($.dt()===1e6)return s
return s*1000},
gcl(){var s=this.gcm()
if($.dt()===1000)return s
return B.a.A(s,1000)},
ap(){var s=this,r=s.b
if(r!=null){s.a=s.a+($.bW.$0()-r)
s.b=null}},
bn(){var s=this.b
this.a=s==null?$.bW.$0():s},
gcm(){var s=this.b
if(s==null)s=$.bW.$0()
return s-this.a}}
A.bi.prototype={
gk(a){return this.a.length},
i(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.e1.prototype={
i(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.fc.prototype={
$1(a){return this.a.ag(a)},
$S:2}
A.fd.prototype={
$1(a){if(a==null)return this.a.cg(new A.e1(a===undefined))
return this.a.cg(a)},
$S:2}
A.cJ.prototype={}
A.bP.prototype={
aK(){var s=0,r=A.A(t.H),q,p=2,o=[],n=this,m,l,k,j,i,h
var $async$aK=A.B(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:p=4
k=n.cy
s=7
return A.n(k.Y(new A.dV(n),n.gd4(),n.cx.d),$async$aK)
case 7:if(n.y){s=1
break}k=k.ao()
n.fx=k
n.db.v(0,k)
k=n.dy
if((k.a.a&30)===0)k.cf()
n.dx.ag(n.fx)
p=2
s=6
break
case 4:p=3
h=o.pop()
m=A.aa(h)
l=A.a9(h)
k=n.dy
if((k.a.a&30)===0)k.ah(m,l)
k=n.dx
if((k.a.a&30)===0)k.ah(m,l)
k=n.db
if(!k.gaD())A.J(k.aq())
i=A.hN(m,l)
k.bd(i.a,i.b)
s=6
break
case 3:s=2
break
case 6:case 1:return A.y(q,r)
case 2:return A.x(o.at(-1),r)}})
return A.z($async$aK,r)},
d5(){var s,r=this,q=r.dy
if((q.a.a&30)===0){s=r.cy.ao()
r.fx=s
r.db.v(0,s)
q.cf()
r.fr.bn()
return}q=r.fr
if(q.gcl()>=200&&!r.cy.Q){s=r.cy.ao()
r.fx=s
r.db.v(0,s)
q.bn()}},
B(){var s=0,r=A.A(t.H),q,p=this
var $async$B=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:if(p.y){s=1
break}s=3
return A.n(p.aO(),$async$B)
case 3:s=4
return A.n(p.a.B(),$async$B)
case 4:s=5
return A.n(p.db.B(),$async$B)
case 5:case 1:return A.y(q,r)}})
return A.z($async$B,r)}}
A.dV.prototype={
$0(){return this.a.y},
$S:15}
A.b3.prototype={
i(a){var s=this
return"HsdPortIndex(port "+s.a+", "+s.b+" ch, "+s.c+" Hz, "+s.f+" samples, t0 "+A.l(s.e)+", lost "+s.r+")"},
$ihl:1,
gk(a){return this.f}}
A.bF.prototype={
i(a){return"HsdGap(port "+this.a+" at "+this.b+": "+this.c+")"}}
A.cK.prototype={
gk(a){return this.b.length}}
A.aq.prototype={
gdJ(){var s,r,q,p,o,n,m
for(s=this.x,s=new A.a8(s,s.r,s.e),r=0;s.l();){q=s.d
p=q.c
o=p>0
if(o){n=q.e
m=q.f
n=n+m/p>r}else n=!1
if(n){r=q.e
if(o)r+=q.f/p}}for(s=this.y,s=new A.a8(s,s.r,s.e);s.l();){q=s.d.b
p=q.length
if(p>0){if(p===0)A.J(A.a1())
o=q[p-1]>r}else o=!1
if(o){if(p===0)A.J(A.a1())
r=q[p-1]}}return r},
i(a){var s=this,r=s.x.a,q=B.c.cA(s.gdJ(),1),p=s.b
return"HsdIndex("+s.a+", "+r+" ports, "+q+" s, "+B.c.cA((p===0?1:s.c/p)*100,0)+"% indexed)"}}
A.ci.prototype={
c8(a){var s,r=this.b
if(r>=0){s=B.a.N(a-r,256)
if(s===0)s=256}else s=1
this.a+=s
this.b=a
return s}}
A.bG.prototype={
gk(a){return this.d}}
A.bE.prototype={
gk(a){return this.c}}
A.dl.prototype={
cI(a,b){var s,r,q,p,o=this,n=o.a
if(n.c<=0){o.e=new Float64Array(64)
s=A.c([],t.b)
for(n=n.b,r=o.b,q=0;q<n;++q){if(r===B.k)p=new Float32Array(64)
else p=new Float64Array(64)
s.push(p)}o.f=s}},
dC(a,b){var s,r,q,p,o,n,m,l=this,k=l.a,j=k.f,i=l.e
if(j===i.length){s=j*2
r=new Float64Array(s)
B.f.G(r,0,j,i)
l.e=r
r=A.c([],t.b)
for(i=l.f,q=i.length,p=l.b,o=0;o<i.length;i.length===q||(0,A.N)(i),++o){n=i[o]
if(p===B.k)m=new Float32Array(s)
else m=new Float64Array(s)
J.iC(m,0,j,n)
r.push(m)}l.f=r}i=l.e
i.$flags&2&&A.i(i)
i[j]=a
for(i=l.f,s=i.length,m=0;m<s;++m){r=i[m]
q=b[m]
r.$flags&2&&A.i(r)
r[j]=q}k.f=j+1}}
A.dR.prototype={
ga2(){var s,r,q,p,o,n,m,l,k,j=this,i=j.c
if(i===$){s=new Uint8Array(4096)
r=t.S
q=A.M(8,-1,!1,r)
p=A.M(8,null,!1,t.B)
o=A.c([],t.G)
n=A.c([],t.Z)
m=new Float64Array(64)
r=A.M(64,0,!1,r)
l=new Uint8Array(64)
k=A.fu()
j.c!==$&&A.l3()
i=j.c=new A.cI(k,!0,s,q,p,o,n,m,r,l,j)}return i},
gbm(){var s=this.ga2().a,r=s.b.ay
if(r<0)return 0
return s.c[r].f},
ao(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=t.S,d=A.K(e,t.dm),c=A.K(e,t.a_)
for(e=f.r,s=t.q,r=t.A,q=t.b,p=0;p<8;++p){o=e[p]
if(o==null)continue
n=o.a
m=n.a
l=n.c
d.p(0,m,new A.b3(m,n.b,l,n.d,n.e,n.f,n.r,n.w))
if(l<=0){k=n.f
n=A.cF(o.e,0,k)
l=A.c([],q)
for(j=o.f,i=j.length,h=0;h<j.length;j.length===i||(0,A.N)(j),++h){g=j[h]
l.push(r.b(g)?A.h8(g,0,k):A.cF(s.a(g),0,k))}c.p(0,m,new A.cK(m,n,l))}}e=f.a
s=e.a.size
r=f.z
q=f.Q
n=f.as
m=f.ga2()
l=m.a
j=f.w
i=f.x
return new A.aq(e.b,s,r,q,n,l,l.b.ay,f.gbm(),d,c,new A.aM(j,j.length,t.e_),new A.aM(i,i.length,t.e),m.w,A.fs(f.at.gck()))},
Y(a,b,c){return this.e8(a,b,c)},
e8(a9,b0,b1){var s=0,r=A.A(t.H),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8
var $async$Y=A.B(function(b2,b3){if(b2===1)return A.x(b3,r)
for(;;)switch(s){case 0:a7=p.at
a7.ap()
o=p.a
n=o.a.size
s=3
return A.n(p.aH(),$async$Y)
case 3:m=b3
l=A.fu()
for(k=p.d,j=k.length,i=0;i<k.length;k.length===j||(0,A.N)(k),++i)l.aT(k[i])
p.as=l.b.at
k=p.ga2()
a8=k
s=4
return A.n(o.T(0,m),$async$Y)
case 4:p.aF(a8.v(0,b3))
p.z=m
h=new Uint8Array(0)
g=new A.bg()
$.dt()
g.ap()
f=m<n?o.T(m,p.b):null
j=b1.a,e=p.b,d=t.H,c=m,b=c
case 5:if(!(f!=null)){s=6
break}a=a9.$0()
if(a==null?!1:a){f.d2()
s=1
break}s=7
return A.n(f,$async$Y)
case 7:a0=b3
a=a0.length
if(a===0){s=6
break}b+=a
f=b<n?o.T(b,e):null
a1=h.length
if(a1===0)a2=a0
else{a=a1+a
a2=new Uint8Array(a)
B.j.G(a2,0,a1,h)
B.j.G(a2,a1,a,a0)}a3=b>=n
if(a3)a4=a2.length
else if(!p.as)a4=a2.length
else{a4=B.j.bj(a2,10)+1
if(a4===0){h=a2
s=5
break}}a5=A.eh(a2,0,a4)
if(p.as||p.ay==null)p.c3(c,a3?n-c:a4)
k.bB(a5)
k.aE(!1)
p.aF(k.aN())
if(a3){k.aE(!0)
k.e=k.f=0
p.aF(k.aN())}p.bO(p.as?a4:b-p.ay.b)
h=A.eh(a2,a4,null)
c+=a4
p.z=c
b0.$0()
s=A.fs(g.gck()).a>=j?8:9
break
case 8:s=10
return A.n(A.dO(B.m,d),$async$Y)
case 10:a=g.b
g.a=a==null?$.bW.$0():a
case 9:s=5
break
case 6:if(p.ay==null){p.c3(m,0)
p.aF(k.B())
p.bO(0)}for(o=p.r,i=0;i<8;++i){a6=o[i]
if(a6!=null){k=a6.d
if(k!=null)k.co()}}p.z=n
p.Q=!0
if(a7.b==null)a7.b=$.bW.$0()
b0.$0()
case 1:return A.y(q,r)}})
return A.z($async$Y,r)},
aH(){var s=0,r=A.A(t.S),q,p=this,o,n,m,l,k,j,i,h
var $async$aH=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)A:switch(s){case 0:o=p.d,n=p.a,m=65536
case 3:s=5
return A.n(n.T(0,m),$async$aH)
case 5:l=b
B.d.a5(o)
for(k=l.length,j=0;;){i=B.j.dS(l,10,j)
if(i===-1){if(k<m){if(j<k)o.push(A.fE(l,j,k))
q=k
s=1
break A}break}o.push(A.fE(l,j,i))
j=i+1
if(j>=k){if(k<m){q=j
s=1
break A}break}h=l[j]
if(h!==67&&h!==69){q=j
s=1
break A}}m*=4
s=3
break
case 4:case 1:return A.y(q,r)}})
return A.z($async$aH,r)},
c3(a,b){var s,r,q,p=this,o=p.f,n=o.length,m=p.ga2().a.e,l=p.e.length,k=A.M(8,null,!1,t.U),j=new A.bE(n,a,b,m,l,k)
for(n=p.r,s=0;s<8;++s){r=n[s]
q=r==null?null:r.c
if(q==null)continue
k[r.a.a]=new A.bG(q.a,q.b,new Float64Array(A.aB(q.c)))}o.push(j)
p.ay=j},
bO(a){var s,r,q,p,o,n=this,m=n.ay,l=m.a,k=m.b,j=m.d,i=m.e,h=A.M(8,null,!1,t.U),g=new A.bE(l,k,a,j,i,h)
g.f=n.e.length!==i
for(k=n.r,j=m.r,s=0;s<8;++s){r=k[s]
q=r==null?null:r.c
if(q==null)continue
p=r.a.a
o=j[p]
if(o==null)o=new A.bG(-1,-1,new Float64Array(0))
o.d=q.a-o.a
h[p]=o}n.f[l]=g
n.ay=g},
aF(a){var s,r,q,p,o,n,m,l,k,j=this
for(s=a.b,r=s.length,q=j.w,p=j.d,o=j.e,n=0;n<s.length;s.length===r||(0,A.N)(s),++n){m=s[n]
if(m instanceof A.b1)continue
l=j.y
if(l<p.length)k=m instanceof A.aI||m instanceof A.b2
else k=!1
if(k){j.y=l+1
continue}if(m instanceof A.aI&&A.iS(m.a))o.push(m.a)
q.push(m)}},
bt(a,b,c,d,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.r,e=f[a]
if(e==null){s=g.ga2().a.c[a].f
r=g.gbm()
q=new A.b3(a,a0,s,c,r>0?c/r:0,0,0,0)
p=g.CW
o=new Float64Array(0)
n=s>0
if(n)m=new A.ci(-1,-1,new Float64Array(a0))
else m=null
e=new A.dl(q,p,m,n?A.hn(a0):null,o,B.L)
e.cI(q,p)
f[a]=e}l=e.a
if(a0!==l.b){++l.w
return}k=e.c
if(k==null){r=g.gbm()
e.dC(r>0?c/r:0,d)
return}f=e.d
f.toString
j=k.c8(b)
if(j>1){i=j-1
l.r+=i
g.x.push(new A.bF(a,k.a-i,i))
if(g.ax.length<a0)g.ax=new Float64Array(a0)
for(q=k.c,h=1;h<j;++h){A.hO(q,d,h,j,g.ax,a0)
f.v(0,g.ax)}}f.v(0,d)
B.f.G(k.c,0,a0,d)
l.f=k.a+1},
dH(a){var s,r,q,p,o,n,m=this
if(!a.f){s=m.ch.j(0,a.e)
if(s!=null){s.e=a.d
return s}}r=A.fu()
for(q=m.d,p=q.length,o=0;o<q.length;q.length===p||(0,A.N)(q),++o)r.aT(q[o])
r.cj()
for(q=a.e,p=m.e,n=0;n<q;++n)r.aT(p[n])
r.b.ay=m.ga2().a.b.ay
r.e=a.d
if(!a.f)m.ch.p(0,q,r)
return r}}
A.es.prototype={
cH(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this
for(s=a0.CW,r=b.b,q=b.d,p=b.c,o=t.b,n=b.a.r,m=a0.r,l=0;l<8;++l){k=n[l]
j=m[l]
i=j==null?null:j.a
if(k==null||i==null||i.c<=0)continue
h=i.b
j=k.a
g=k.b
f=new Float64Array(h)
e=k.c
if(e.length===h)B.f.cD(f,0,e)
r[l]=new A.ci(j,g,f)
q[l]=h
j=A.c([],o)
for(d=0;d<h;++d){g=k.d
if(s===B.k)c=new Float32Array(g)
else c=new Float64Array(g)
j.push(c)}p[l]=j}},
bt(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.b[a]
if(g==null||e!==h.d[a])return
s=h.c[a]
s.toString
r=h.a.r[a].a+1
q=g.c8(b)
p=B.d.gD(s).length
if(q>1){if(h.e.length<e)h.e=new Float64Array(e)
for(o=g.c,n=1;n<q;++n){m=g.a-q+n-r
if(m<0||m>=p)continue
A.hO(o,d,n,q,h.e,e)
for(l=h.e,k=0;k<e;++k){j=s[k]
i=l[k]
j.$flags&2&&A.i(j)
j[m]=i}}}m=g.a-r
if(m>=0&&m<p)for(k=0;k<e;++k){o=s[k]
l=d[k]
o.$flags&2&&A.i(o)
o[m]=l}B.f.G(g.c,0,e,d)},
e6(){var s,r,q,p,o=A.c([],t.bg)
for(s=this.a.r,r=this.c,q=0;q<8;++q){p=r[q]
if(p==null)p=null
else{s[q].toString
p=new A.d4(p)}o.push(p)}return new A.bv(o)}}
A.dQ.prototype={
cn(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=this,a2=A.c([],t.gz)
for(s=a1.c,r=a3.z,q=r.b,p=r.a;s<q;++s){if(s>=q)A.J(A.b4(s,q,r,null,"index"))
a2.push(A.iR(p[s]))}a1.c=q
o=A.c([],t.t)
for(s=a1.d,r=a3.Q,q=r.b,p=r.a;s<q;++s){if(s>=q)A.J(A.b4(s,q,r,null,"index"))
n=p[s]
o.push(n.a)
o.push(n.b)
o.push(n.c)}a1.d=q
m=A.c([],t.d)
for(r=a3.y,r=new A.a8(r,r.r,r.e),q=t.N,p=t.X,l=a1.e,k=t.A,j=t.b;r.l();){i=r.d
h=i.a
g=l.j(0,h)
if(g==null)g=0
f=i.b
e=f.length
if(e<=g)continue
f=new Float64Array(A.aB(A.cF(f,g,e)))
d=A.c([],j)
for(i=i.c,c=i.length,b=0;b<i.length;i.length===c||(0,A.N)(i),++b){a=i[b]
d.push(k.b(a)?new Float32Array(A.aB(A.h8(a,g,e))):new Float64Array(A.aB(J.iE(a,g,e))))}m.push(A.cR(["port",h,"times",f,"channels",d],q,p))
l.p(0,h,e)}a0=a1.b?null:a1.a
a1.b=!0
r=a3.f.e
l=A.c([],t.dd)
for(k=a3.x,k=new A.a8(k,k.r,k.e),j=t.a;k.l();){i=k.d
l.push(A.c([i.a,i.b,i.c,i.d,i.e,i.f,i.r,i.w],j))}return A.cR(["header",a0,"name",a3.a,"fileLength",a3.b,"indexedBytes",a3.c,"complete",a3.d,"randomAccess",a3.e,"refPortIdx",a3.r,"refRate",a3.w,"sampleRefIdx",r,"ports",l,"irregular",m,"events",a2,"gaps",o,"corrupt",a3.as,"elapsedUs",a3.at.a],q,p)}}
A.fp.prototype={
$3$body$id(a,b,c){var s={}
s.t=a
if(c!=null)s.id=c
if(b!=null)s.b=A.fW(b)
this.a.postMessage(s)},
$1(a){return this.$3$body$id(a,null,null)},
$2$body(a,b){return this.$3$body$id(a,b,null)},
$S:16}
A.fm.prototype={
cC(a3){var s=0,r=A.A(t.H),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
var $async$$1=A.B(function(a4,a5){if(a4===1){o.push(a5)
s=p}for(;;)switch(s){case 0:d=t.F.a(A.fq(a3.b))
c=B.c.Z(A.U(d.j(0,"chunkBytes")))
b=B.c.Z(A.U(d.j(0,"cacheBytes")))
a=B.c.Z(A.U(d.j(0,"derivedCacheCount")))
a0=A.fs(B.c.Z(A.U(d.j(0,"indexSliceUs"))))
a1=B.c.Z(A.U(d.j(0,"filteredCacheBytes")))
d=A.iO(B.K,t.ge).j(0,d.j(0,"precision"))
m=new A.cJ(c,b,a,a0,a1,d==null?B.o:d)
l=A.cr(a3.blob)
h=A.hG(a3.name)
k=h==null?null:h
j=null
p=4
d=k
g=A.cr(l)
if(d==null){d=A.fx(g,"File")
d=d?g.name:"blob"}s=7
return A.n(A.dW(new A.ep(g,d),m),$async$$1)
case 7:j=a5
p=2
s=6
break
case 4:p=3
a2=o.pop()
i=A.aa(a2)
n.b.$2$body(1,J.aE(i))
s=1
break
s=6
break
case 3:s=2
break
case 6:n.a.a=j
d=t.S
e=new A.dQ(j.cy.d,A.K(d,d))
d=n.b
c=j.fx
c===$&&A.l4()
d.$2$body(0,e.cn(c))
c=j.db
new A.aw(c,A.t(c).h("aw<1>")).cq(new A.fn(d,e))
c=j.x
new A.aw(c,A.t(c).h("aw<1>")).cq(new A.fo(d))
case 1:return A.y(q,r)
case 2:return A.x(o.at(-1),r)}})
return A.z($async$$1,r)},
$1(a){return this.cC(a)},
$S:17}
A.fn.prototype={
$1(a){return this.a.$2$body(2,this.b.cn(a))},
$S:18}
A.fo.prototype={
$1(a){return this.a.$2$body(3,A.cR(["key",a.a,"progress",a.b,"done",a.c],t.N,t.X))},
$S:19}
A.fh.prototype={
$2(a,b){var s=this.a
b.$0().bp(new A.fi(s,a),new A.fj(s,a),t.H)},
$S:20}
A.fi.prototype={
$1(a){return this.a.$3$body$id(4,a,this.b)},
$S:21}
A.fj.prototype={
$1(a){return this.a.$3$body$id(5,J.aE(a),this.b)},
$S:22}
A.fk.prototype={
$1(a){var s,r=this,q=A.cr(a.data),p=A.fK(A.fJ(q.t)),o=A.hE(q.id),n=o==null?null:A.fK(o)
if(n==null)n=-1
s=new A.fl(q)
switch(p){case 10:r.b.$1(q)
break
case 11:r.c.$2(n,new A.fe(r.a,s))
break
case 12:r.c.$2(n,new A.ff(r.a,s))
break
case 13:r.c.$2(n,new A.fg(r.a))
break}},
$S:23}
A.fl.prototype={
$0(){return t.F.a(A.fq(this.a.b))},
$S:37}
A.fe.prototype={
$0(){var s=0,r=A.A(t.J),q,p=this,o,n,m
var $async$$0=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:n=p.a.a
n.toString
o=p.b.$0()
m=A
s=3
return A.n(n.aQ(new A.dL(A.hI(o.j(0,"channels")),A.U(o.j(0,"t0")),A.U(o.j(0,"t1")),B.c.Z(A.U(o.j(0,"bins"))),A.hJ(t.F.a(o.j(0,"derived"))),A.eV(o.j(0,"binStats")))),$async$$0)
case 3:q=m.kN(b)
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$$0,r)},
$S:9}
A.ff.prototype={
$0(){var s=0,r=A.A(t.J),q,p=this,o,n,m
var $async$$0=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:m=p.a.a
m.toString
o=p.b.$0()
s=3
return A.n(m.aU(new A.e5(A.hI(o.j(0,"channels")),A.U(o.j(0,"t0")),A.U(o.j(0,"t1")),A.hJ(t.F.a(o.j(0,"derived"))))),$async$$0)
case 3:n=b
q=A.cR(["start",n.a,"samplingRate",n.b,"channels",n.c],t.N,t.X)
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$$0,r)},
$S:9}
A.fg.prototype={
$0(){var s=0,r=A.A(t.P),q,p=this,o,n
var $async$$0=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:n=p.a.a
n=n==null?null:n.B()
if(!(n instanceof A.o)){o=new A.o($.m,t.D)
o.a=8
o.c=n
n=o}s=3
return A.n(n,$async$$0)
case 3:q=null
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$$0,r)},
$S:26}
A.cG.prototype={
aT(a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=this,a2=null,a3="1"
a4=A.ky(a4)
s=a4.length
if(s>=3){if(!B.d.bg(B.N,B.b.H(a4,1,3))){r=a1.r
r.a=(r.a+=a4)+"\n"}a1.f=a4}if(B.b.E(a4,"E")){q=B.b.dR(a4,"_")
if(q!==-1&&q+1<s){p=A.H(B.b.H(a4,1,q),10)
if(p==null){$.w().q(B.e,"Invalid error code: "+a4,a2,a2)
return a2}s=a1.e
r=B.b.U(a4,q+1)
o=B.O.j(0,p)
n=new A.cB(s,p,r,o==null?"Unknown error code "+A.l(p)+".":o)
a1.d.push(n)
return n}$.w().q(B.e,"Invalid error format: "+a4,a2,a2)
return a2}if(s<4||a4[0]!=="C"){$.w().q(B.e,"Unrecognized command line: "+a4,a2,a2)
return a2}m=a4[2]
l=B.b.U(a4,3)
k=a4[1]
if(k==="S")switch(m){case"T":if(l.length===6){j=A.H(B.b.H(l,0,2),10)
i=A.H(B.b.H(l,2,4),10)
h=A.H(B.b.H(l,4,6),10)
if(!(j!=null&&i!=null&&h!=null))$.w().q(B.e,"Invalid system time: "+l,a2,a2)}else $.w().q(B.e,"Invalid system time format: "+l,a2,a2)
break
case"D":if(l.length===8){g=A.H(B.b.H(l,0,4),10)
i=A.H(B.b.H(l,4,6),10)
f=A.H(B.b.H(l,6,8),10)
if(!(g!=null&&i!=null&&f!=null))$.w().q(B.e,"Invalid system date: "+l,a2,a2)}else $.w().q(B.e,"Invalid system date format: "+l,a2,a2)
break
default:$.w().q(B.n,"Unhandled system configuration command "+a4,a2,a2)}else if(k==="D")switch(m){case"B":if(A.H(l,10)!=null)a1.b.d.push(new A.cx())
else $.w().q(B.e,"Invalid battery voltage value: "+l,a2,a2)
break
case"V":break
case"N":if(A.H(l,16)==null)$.w().q(B.e,"Invalid device number: "+l,a2,a2)
break
case"T":if(A.H(l,16)==null)$.w().q(B.e,"Invalid device type: "+l,a2,a2)
break
case"A":B.b.E(l,a3)
break
case"U":B.b.E(l,a3)
break
case"D":B.b.E(l,a3)
break
case"S":B.b.E(l,a3)
break
case"X":B.b.E(l,a3)
break
case"O":B.b.E(l,a3)
break
case"H":if(A.H(l,10)==null)$.w().q(B.e,"Invalid battery shutdown threshold: "+l,a2,a2)
break
case"W":if(B.b.E(l,"L")){l=B.b.U(l,1)
if(A.H(l,10)==null)$.w().q(B.e,"Invalid low batt lower threshold: "+l,a2,a2)}else if(B.b.E(l,"H")){l=B.b.U(l,1)
if(A.H(l,10)==null)$.w().q(B.e,"Invalid low batt higher threshold: "+l,a2,a2)}else $.w().q(B.e,"Invalid low batt threshold format: "+l,a2,a2)
break
case"F":a1.b.at=B.b.E(l,a3)
break
case"E":B.b.E(l,a3)
break
default:$.w().q(B.n,"Unhandled device configuration command "+a4,a2,a2)}else if(k.charCodeAt(0)>=48&&k.charCodeAt(0)<56){e=a1.c[k.charCodeAt(0)-48]
switch(m){case"I":if(A.H(l,16)==null)$.w().q(B.e,"Invalid board_id hex value: "+l,a2,a2)
break
case"E":e.c=B.b.E(l,a3)
break
case"N":d=A.H(l,10)
if(d!=null)e.d=d
else $.w().q(B.e,"Invalid number of channels: "+l,a2,a2)
break
case"T":e.e=l
break
case"R":d=A.H(l,10)
if(d!=null)e.f=d
else $.w().q(B.e,"Invalid sampling rate: "+l,a2,a2)
break
case"P":a1.d8(e,l)
break
case"W":for(s=A.hW(l),r=s.length,o=e.w,c=0,b=0;b<s.length;s.length===r||(0,A.N)(s),++b){a=s[b]
a0=A.kz(a)
if(a0!=null&&c<o.length)o[c].w=a0
else $.w().q(B.e,'Invalid weight "'+a+'" for channel '+c,a2,a2);++c}s=e.d
if(c!==s)$.w().q(B.e,"Number of weights ("+c+") does not match number of channels ("+s+") for port "+e.a,a2,a2)
break
default:e.x.push(new A.d7())}}else $.w().q(B.n,"Unhandled configuration command "+a4,a2,a2)
return a2},
d8(a,b){var s,r,q,p,o,n,m,l=null,k=A.hW(b)
if(k.length<5){$.w().q(B.e,"Invalid channel property format: "+b,l,l)
return}s=A.H(k[0],10)
r=A.H(k[3],10)
q=A.H(k[4],10)
if(s==null||r==null||q==null){$.w().q(B.e,"Invalid channel property values: "+b,l,l)
return}p=new A.bt()
p.d=r
B.c.W(r*0.3010299956639812)
p.f=q
o=s>=0
if(o&&a.w.length!==s+1){n=a.w
m=s+1
if(n.length>m)B.d.sk(n,m)
else while(n.length<m)n.push(new A.bt())}if(o&&s<a.d)a.w[s]=p
else $.w().q(B.e,"Channel number "+A.l(s)+" out of range for port "+a.a,l,l)
this.dF()},
cj(){var s,r,q,p,o,n,m
for(s=this.c,r=-1,q=-1,p=-1,o=0;o<8;++o){n=s[o]
if(n.d>0&&n.c){if(n.e==="eeg"&&r===-1)r=o
m=n.f
if(m>q){p=o
q=m}}}if(r!==-1&&s[r].f===q)this.b.ay=r
else{s=this.b
if(p!==-1)s.ay=p
else{s.ay=-1
return!1}}return!0},
dF(){var s,r,q,p,o,n,m,l
for(s=this.c,r=s.length,q=0;q<r;++q){p=s[q]
if(p.c){o=p.d
o=o>0&&p.w.length===o}else o=!1
if(o){for(o=p.d,n=p.w,m=8,l=0;l<o;++l)m+=n[l].d
p.r=m&65535
if(B.a.N(m,8)!==0)$.w().q(B.J,"Port "+p.a+" sample length in bits is not a multiple of 8: "+m,null,null)}else p.r=0}}}
A.ed.prototype={}
A.eb.prototype={}
A.ec.prototype={}
A.cx.prototype={}
A.dK.prototype={}
A.bt.prototype={}
A.d7.prototype={}
A.cD.prototype={}
A.cB.prototype={
i(a){return"E"+this.b+" ("+this.c+"): "+this.d}}
A.a7.prototype={}
A.aI.prototype={
i(a){return"HsConfigCommand("+this.a+" @ "+this.b+")"}}
A.b2.prototype={
i(a){return"HsDeviceErrorEvent("+this.a.i(0)+")"}}
A.b1.prototype={
i(a){return"HsCorruptSamples("+this.a+", total "+this.b+": "+this.c+")"}}
A.bD.prototype={
i(a){return"HsSampleDiscontinuity(port "+this.a+": "+this.b+" -> "+this.c+")"}}
A.d1.prototype={
gk(a){return this.c.length},
i(a){return"SampleBlock(port "+this.a+", "+this.c.length+" samples x "+this.b+" channels)"}}
A.eY.prototype={
$0(){var s,r,q=new Uint8Array(256)
B.j.C(q,0,256,255)
for(s=0;s<10;++s)q[48+s]=s
for(s=0;s<6;++s){r=10+s
q[65+s]=r
q[97+s]=r}return q},
$S:27}
A.f0.prototype={
$0(){var s,r=A.M(64,1,!1,t.S)
for(s=1;s<64;++s)r[s]=r[s-1]*2
return r},
$S:28}
A.cH.prototype={}
A.cI.prototype={
v(a,b){this.bB(b)
this.aE(!1)
return this.aN()},
B(){var s=this
s.aE(!0)
s.e=s.f=0
return s.aN()},
bB(a){var s,r,q,p,o,n,m=this,l=a.length
if(l===0)return
s=m.f
r=m.d
q=r.length
if(s+l>q){p=m.e
o=s-p
s=o+l
if(s<=q&&p>0)B.j.J(r,0,o,r,p)
else{n=q*2
while(n<s)n*=2
s=new Uint8Array(n)
B.j.J(s,0,o,r,p)
m.d=s}m.e=0
m.f=o
s=o}B.j.G(m.d,s,s+l,a)
m.f+=l},
aN(){var s,r,q,p,o,n=this
for(s=n.Q,r=n.as,q=0;q<8;++q){p=s[q]
if(p!=null&&p.d!==0)r.push(p.ek(0))}s=n.x
if(s>0){n.at.push(new A.b1(s,n.w,n.y))
n.x=0}if(r.length===0&&n.at.length===0)return B.F
A.bO(r,t.gb)
s=n.at
o=A.bO(s,t.eJ)
B.d.a5(r)
B.d.a5(s)
return new A.cH(o)},
aC(a){var s,r,q
for(s=this.f,r=this.d,q=a;q<s;++q)if(r[q]===10)return q
return-1},
a1(a){++this.w;++this.x
this.y=a},
aE(a){if(this.b&&!this.da(a))return
while(this.d9(a));},
da(a){var s,r,q,p,o=this
for(s=!a;;){r=o.aC(o.e)
if(r===-1){if(a&&o.e<o.f){o.aZ(o.e,o.f,!1)
o.e=o.f}return!1}q=r+1
if(q>=o.f&&s)return!1
o.aZ(o.e,q,!1)
o.e=q
if(q>=o.f)return!1
p=o.d[q]
if(p!==67&&p!==69){o.b=!1
o.a.cj()
return!0}}},
d9(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
if(d.r){s=d.aC(d.e)
if(s===-1){d.e=d.f
return!1}d.e=s+1
d.r=!1}r=d.e
q=d.f
if(r>=q)return!1
p=d.d
o=p[r]
if(o===67||o===69){s=d.aC(r)
if(s===-1){if(!a)return!1
d.bS(d.e,d.f)
d.e=d.f
return!1}r=s+1
d.bS(d.e,r)
d.e=r
return!0}if(o<48||o>57||o-48>=8){d.a1("Invalid port index character: "+o);++d.e
if(o!==10)d.r=!0
return!0}n=o-48
m=d.a
l=m.c[n]
k=m.b.at
if(!l.c){if(k){s=d.aC(r)
if(s===-1){if(!a)return!1
d.e=d.f}else d.e=s+1}else d.e=r+1
d.a1("Sample from disabled port "+n)
return!0}j=l.r/8|0
if(k){i=1+j*2+1
if(q-r<i)return!1
q=d.ch
m=j+1
if(q.length<m)q=d.ch=new Uint8Array(m)
q.$flags&2&&A.i(q)
q[0]=o
h=r+1
for(g=1;g<=j;++g){r=$.iq()
q[g]=(r[p[h]]<<4|r[p[h+1]])&255
h+=2}if(p[h]!==10){d.a1("Sample does not end with newline for port "+n)
r=d.e
f=r+i
g=r+1
r=d.d
for(;;){if(!(g<f)){s=-1
break}if(r[g]===10){s=g
break}++g}if(s!==-1)d.e=s+1
else{d.e=f
d.r=!0}return!0}d.e+=i
d.bT(q,m,l)}else{i=1+j
if(q-r<i)return!1
e=A.eh(p,r,r+i)
d.e+=i
d.bT(e,i,l)}return!0},
aZ(a,b,c){var s=A.eh(this.d,a,b),r=this.a,q=r.aT(new A.eR(!0).cU(s,0,null,!0))
r=q!=null?new A.b2(q):new A.aI(r.f,r.e)
this.at.push(r)},
bS(a,b){if(b-a<=2){this.a1("Sample too short")
return}this.aZ(a,b,!0)},
bT(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this
if(a1<=2){a.a1("Sample too short")
return}s=a2.a
r=a0[1]
q=a.a
if(s===q.b.ay)++q.e
p=q.e
o=a2.d
q=a2.w
if(q.length<o){a.a1("Port "+s+" channels not configured")
return}if(a.ax.length<o){a.ax=new Float64Array(o)
a.ay=A.M(o,0,!1,t.S)}for(n=(a2.r/8|0)+2,m=0,l=2,k=7,j=0;j<o;++j){i=q[j]
h=i.d
if(h>53){++a.w;++a.x
a.y="Channel "+j+" of port "+s+" has more than 53 bits"
return}if(h>m)m=h
g=h
f=0
for(;;){if(!(g>0&&l<n))break
e=l<a1?a0[l]:0
if(g>8&&k===7){f=f*256+e
g-=8;++l}else{d=k+1
if(g>k){f=f*J.aZ($.du(),d)+(e&B.a.bv(1,d)-1)
g-=d;++l
k=7}else{f=f*J.aZ($.du(),g)+(B.a.dv(e,d-g)&B.a.bv(1,g)-1)
k-=g
g=0}}}d=i.f
switch(d){case 0:break
case 1:if(h>0&&f>=J.aZ($.du(),h-1))f-=J.aZ($.du(),h)
break
default:++a.w;++a.x
a.y="Unknown coding "+d+" for port "+s+", channel "+j
return}a.ay[j]=f
d=a.ax
c=i.w
d.$flags&2&&A.i(d)
d[j]=f*c}q=a.z
b=q[s]
if(b!==-1&&r!==B.a.N(b+1,256))a.at.push(new A.bD(s,b,r,p))
q[s]=r
a.CW.bt(s,r,p,a.ax,o)
return}}
A.b6.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.b6&&this.b===b.b},
S(a,b){return this.b-b.b},
gt(a){return this.b},
i(a){return this.a}}
A.dX.prototype={
i(a){return"["+this.a.a+"] "+this.d+": "+this.b}}
A.b8.prototype={
gcp(){var s=this.b,r=s==null?null:s.a.length!==0,q=this.a
return r===!0?s.gcp()+"."+q:q},
gdY(){var s,r
if(this.b==null){s=this.c
s.toString
r=s}else{s=$.fY().c
s.toString
r=s}return r},
q(a,b,c,d){var s,r=this,q=a.b
if(q>=r.gdY().b){if(q>=2000){A.hj()
a.i(0)}q=r.gcp()
Date.now()
$.hd=$.hd+1
s=new A.dX(a,b,q)
if(r.b==null)r.bX(s)
else $.fY().bX(s)}},
bX(a){return null}}
A.dZ.prototype={
$0(){var s,r,q,p=this.a
if(B.b.E(p,"."))A.J(A.L("name shouldn't start with a '.'",null))
if(B.b.dK(p,"."))A.J(A.L("name shouldn't end with a '.'",null))
s=B.b.bj(p,".")
if(s===-1)r=p!==""?A.dY(""):null
else{r=A.dY(B.b.H(p,0,s))
p=B.b.U(p,s+1)}q=new A.b8(p,r,A.K(t.N,t.L))
if(r==null)q.c=B.n
else r.d.p(0,p,q)
return q},
$S:29}
A.au.prototype={
aX(a){var s=this.a
if(B.a.N(s.length,6)!==0)throw A.a(A.dw(s,"coefficients","not 6 per row"))},
cF(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this.a,f=g.length/6|0,e=new Float64Array(f*2)
for(s=1,r=0;r<f;++r){q=r*6
p=g[q]
o=g[q+1]
n=g[q+2]
m=g[q+4]
l=g[q+5]
k=n-l*p
j=1+m+l
i=(o-m*p+k)/j
h=r*2
e[h]=s*i
e[h+1]=s*(k-l*i)
s*=(p+o+n)/j}return e},
c9(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=a0.length,a=this.a
for(s=a.length/6|0,r=a1.$flags|0,q=a0.$flags|0,p=0;p<s;++p){o=p*6
n=a[o]
m=a[o+1]
l=a[o+2]
k=a[o+4]
j=a[o+5]
i=p*2
h=a1[i]
g=i+1
f=a1[g]
if(!a2)for(e=0;e<b;++e){d=a0[e]
c=n*d+h
h=m*d-k*c+f
f=l*d-j*c
q&2&&A.i(a0)
a0[e]=c}else for(e=b-1;e>=0;--e){d=a0[e]
c=n*d+h
h=m*d-k*c+f
f=l*d-j*c
q&2&&A.i(a0)
a0[e]=c}r&2&&A.i(a1)
a1[i]=h
a1[g]=f}},
dD(a,b){return this.c9(a,b,!1)},
dN(a){var s,r,q,p,o,n,m,l,k,j,i=this,h=a.length,g=i.a.length
if(g===0||h<2)return
s=h-1
r=Math.min(s,3*(2*(g/6|0)+1)*10)
g=h+2*r
q=new Float64Array(g)
for(p=2*a[0],o=r+h,s=2*a[s],n=h-2,m=0;m<r;++m){q[m]=p-a[r-m]
q[o+m]=s-a[n-m]}for(m=0;m<h;++m)q[r+m]=a[m]
l=i.cF()
s=l.length
k=new Float64Array(s)
for(m=0;m<s;++m)k[m]=l[m]*q[0]
i.dD(q,k)
j=q[g-1]
for(m=0;m<s;++m)k[m]=l[m]*j
i.c9(q,k,!0)
for(g=a.$flags|0,m=0;m<h;++m){s=q[r+m]
g&2&&A.i(a)
a[m]=s}}}
A.e6.prototype={
$2(a,b){return a+b.a.length},
$S:30}
A.eH.prototype={
gk(a){return this.d}}
A.ay.prototype={}
A.dz.prototype={
aO(){var s=0,r=A.A(t.H),q,p=this,o,o
var $async$aO=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:if(p.y){s=1
break}p.y=!0
o=p.z
o=new A.a8(o,o.r,o.e)
for(0;o.l();)o.d.f=!0
p.f.a5(0)
p.Q.a5(0)
s=3
return A.n(p.x.B(),$async$aO)
case 3:case 1:return A.y(q,r)}})
return A.z($async$aO,r)},
dG(a,b){var s,r=this,q=r.f,p=q.O(0,a)
if(p!=null){q.p(0,a,p)
return A.h9(p,t.c)}q=r.r
s=q.j(0,a)
if(s==null){s=r.aw(a,b).cB(new A.dH(r,a))
q.p(0,a,s)
q=s}else q=s
return q},
aw(a,b){return this.cV(a,b)},
cV(a4,a5){var s=0,r=A.A(t.c),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
var $async$aw=A.B(function(a6,a7){if(a6===1)return A.x(a7,r)
for(;;)switch(s){case 0:e=p.cy
d=e.f
c=d[a4]
s=3
return A.n(p.a.T(c.b,c.c),$async$aw)
case 3:b=a7
a=A.M(8,null,!1,t.cL)
a0=A.M(8,null,!1,t.c0)
a1=t.S
a2=A.M(8,0,!1,a1)
a3=new A.es(c,a,a0,a2,new Float64Array(64))
a3.cH(c,e)
a=e.dH(c)
a0=new Uint8Array(4096)
a2=A.M(8,-1,!1,a1)
o=A.M(8,null,!1,t.B)
n=A.c([],t.G)
m=A.c([],t.Z)
l=new Float64Array(64)
a1=A.M(64,0,!1,a1)
k=new Uint8Array(64)
j=new A.cI(a,!1,a0,a2,o,n,m,l,a1,k,a3)
j.v(0,b)
j.B()
i=a3.e6()
h=e.Q||a4<d.length-1
if(a5&&h&&!p.y){e=p.f
e.p(0,a4,i)
d=p.w=p.w+i.gbw()
a=A.t(e).h("a2<1>")
a0=p.b
for(;;){if(!(d>a0&&e.a>1))break
g=new A.a2(e,a).gn(0)
if(!g.l())A.J(A.a1())
f=g.gm()
d=p.w-e.O(0,f).gbw()
p.w=d}}q=i
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$aw,r)},
cP(a,b){var s,r,q,p,o,n,m,l=this.cy.f,k=l.length-1
for(s=a>=0,r=a<8,q=0,p=0;q<=k;){o=B.a.be(q+k,1)
n=l[o]
n=s&&r?n.r[a]:null
m=n==null?null:n.a+1
if((m==null?0:m)<=b){q=o+1
p=o}else k=o-1}return p},
ac(a,b,c,d,e,f,g,h){return this.df(a,b,c,d,e,f,g,h)},
df(a6,a7,a8,a9,b0,b1,b2,b3){var s=0,r=A.A(t.H),q=this,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5
var $async$ac=A.B(function(b4,b5){if(b4===1)return A.x(b5,r)
for(;;)switch(s){case 0:a0=q.cP(a6,a7)
a1=!b3
a2=a6>=0
a3=q.cy.f
a4=a6<8
a5=a7
case 2:if(!(a5<a8&&a0<a3.length)){s=3
break}p=a3[a0]
o=a2&&a4?p.r[a6]:null
if(o==null||o.d===0){++a0
s=4
break}n=o.a+1
m=n+o.d
if(m<=a5){++a0
s=4
break}s=a1?5:6
break
case 5:s=7
return A.n(q.V(),$async$ac)
case 7:case 6:l=b2.j(0,a0)
s=l==null?8:9
break
case 8:s=10
return A.n(q.dG(a0,b3),$async$ac)
case 10:l=b5
b2.p(0,a0,l)
case 9:k=l.b[a6]
if(k!=null){j=Math.max(a5,n)
i=Math.min(a8,m)
for(p=a9.length,h=k.b,g=b1+(j-a7),f=0;f<p;++f){e=h[a9[f]]
d=b0[f]
for(c=d.$flags|0,b=j;b<i;++b){a=e[b-n]
c&2&&A.i(d)
d[g+b-j]=a}}a5=i}++a0
case 4:s=2
break
case 3:return A.y(null,r)}})
return A.z($async$ac,r)},
bR(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=null,b=a.length
if(b===0)throw A.a(A.L("No channels requested",c))
s=t.S
r=A.K(s,t.dw)
for(q=this.cy.r,p=c,o=1/0,n=0;n<a.length;a.length===b||(0,A.N)(a),++n,p=i){m=a[n]
l=m.a
k=q[l]
j=k==null?c:k.a
if(j==null)throw A.a(A.L("Stream "+l+" has no samples",c))
i=j.c
if(i<=0)throw A.a(A.L("Stream "+l+" is irregular",c))
k=m.b
if(k<0||k>=j.b)throw A.a(A.Q(k,0,j.b-1,"channel",c))
if(p!=null&&p!==i)throw A.a(A.L("Channels have different sampling rates",c))
r.p(0,l,j)
h=j.e
if(h<o)o=h}g=A.K(s,s)
for(b=new A.ad(r,r.$ti.h("ad<1,2>")).gn(0),f=0;b.l();){e=b.d
s=e.b
p.toString
d=B.c.e7((s.e-o)*p)
g.p(0,e.a,d)
f=Math.max(f,d+s.f)}p.toString
return new A.eH(a,p,o,f,g)},
ab(a,b,c,d){return this.de(a,b,c,d)},
de(a6,a7,a8,a9){var s=0,r=A.A(t.E),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5
var $async$ab=A.B(function(b0,b1){if(b0===1)return A.x(b1,r)
for(;;)switch(s){case 0:a4=Math.max(0,a8-a7)
a5=A.c([],t.w)
for(o=a6.a,n=0;n<o.length;++n){m=new Float64Array(a4)
B.f.C(m,0,a4,0/0)
a5.push(m)}m=t.S
l=A.K(m,t.bW)
for(k=t.t,n=0;n<o.length;++n){j=o[n].a
i=l.j(0,j)
if(i==null){i=A.c([],k)
l.p(0,j,i)
j=i}else j=i
J.h_(j,n)}h=A.K(m,t.c)
m=new A.ad(l,l.$ti.h("ad<1,2>")).gn(0),j=t.b,i=a6.e,g=p.cy.r
case 3:if(!m.l()){s=4
break}f=m.d
e=f.a
d=i.j(0,e)
d.toString
c=g[e]
b=(c==null?null:c.a).f
a=Math.max(0,a7-d)
a0=Math.min(b,a8-d)
if(a>=a0){s=3
break}c=A.c([],k)
for(a1=f.b,a2=J.a_(a1),a3=a2.gn(a1);a3.l();)c.push(o[a3.gm()].b)
a3=A.c([],j)
for(a1=a2.gn(a1);a1.l();)a3.push(a5[a1.gm()])
s=5
return A.n(p.ac(e,a,a0,c,a3,a+d-a7,h,a9),$async$ab)
case 5:s=3
break
case 4:q=a5
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$ab,r)},
a_(a,b,c,d,e){return this.cX(a,b,c,d,e)},
bN(a,b,c,d){return this.a_(a,b,c,d,!0)},
cX(a,b,c,d,a0){var s=0,r=A.A(t.E),q,p=this,o,n,m,l,k,j,i,h,g,f,e
var $async$a_=A.B(function(a1,a2){if(a1===1)return A.x(a2,r)
for(;;)switch(s){case 0:if(!d.gai()&&!d.gcv()&&d.f==null){q=p.ab(a,b,c,a0)
s=1
break}s=a0&&d.gai()?3:5
break
case 3:s=6
return A.n(p.aA(a,b,c,d),$async$a_)
case 6:s=4
break
case 5:s=7
return A.n(p.a3(a,b,c,d,a0),$async$a_)
case 7:case 4:o=a2
n=d.f
if(n!=null){m=Math.max(0,c-b)
l=new Float64Array(m)
for(k=J.R(o),j=0;j<m;++j){for(i=n.length,h=0,g=0,f=0;f<n.length;n.length===i||(0,A.N)(n),++f){e=k.j(o,n[f])[j]
if(isNaN(e))continue
h+=e;++g}l[j]=g===0?0/0:h/g}k.v(o,l)}q=o
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$a_,r)},
a3(a,b,c,d,e){return this.di(a,b,c,d,e)},
dh(a,b,c,d){return this.a3(a,b,c,d,!0)},
di(a5,a6,a7,a8,a9){var s=0,r=A.A(t.E),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4
var $async$a3=A.B(function(b0,b1){if(b0===1)return A.x(b1,r)
for(;;)switch(s){case 0:a1=a5.b
a2=a8.ct(a1)
a3=Math.max(0,a6-a2)
s=3
return A.n(p.ab(a5,a3,Math.max(a3,Math.min(a5.d,a7+a2)),a9),$async$a3)
case 3:a4=b1
A.kC(a4,a8)
s=a8.gai()?4:5
break
case 4:o=a8.a
n=a8.b
m=a1/2
l=A.c([],t.c1)
if(o>0&&o<m){k=6.283185307179586*o/a1
j=Math.cos(k)
i=Math.sin(k)/1.4142135623730951
h=1+i
g=(1+j)/2/h
o=new Float64Array(A.aB(A.c([g,-2*g,g,1,-2*j/h,(1-i)/h],t.v)))
f=new A.au(o)
f.aX(o)
l.push(f)}if(n>0&&n<m){k=6.283185307179586*n/a1
e=1/(1+Math.tan(k/30/2))
a1=e*(-2*Math.cos(k))
a1=new Float64Array(A.aB(A.c([e,a1,e,1,a1,2*e-1],t.v)))
o=new A.au(a1)
o.aX(a1)
l.push(o)}d=A.jk(l)
a1=J.W(a4),o=!a9
case 6:if(!a1.l()){s=7
break}n=a1.gm()
for(l=n.length,c=0;c<l;c=b){for(;;){if(!(c<l&&isNaN(n[c])))break;++c}b=c
for(;;){if(!(b<l&&!isNaN(n[b])))break;++b}if(b-c>1)d.dN(A.cF(n,c,b))}s=o?8:9
break
case 8:s=10
return A.n(p.V(),$async$a3)
case 10:case 9:s=6
break
case 7:case 5:a=Math.max(0,a7-a6)
a0=a6-a3
a1=A.c([],t.w)
for(o=J.W(a4),n=a0+a;o.l();)a1.push(A.cF(o.gm(),a0,n))
q=a1
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$a3,r)},
aA(a,b,c,d){return this.d1(a,b,c,d)},
d1(a2,a3,a4,a5){var s=0,r=A.A(t.E),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
var $async$aA=A.B(function(a6,a7){if(a6===1)return A.x(a7,r)
for(;;)switch(s){case 0:a0=Math.max(0,a4-a3)
a1=A.c([],t.w)
for(o=a2.a,n=0;n<o.length;++n){m=new Float64Array(a0)
B.f.C(m,0,a0,0/0)
a1.push(m)}if(a0===0){q=a1
s=1
break}l=B.a.A(a3,16384)
k=B.a.A(a4-1,16384)
j=l
case 3:if(!(j<=k)){s=5
break}s=6
return A.n(p.c6(a2,a5,j),$async$aA)
case 6:i=a7
h=j*16384
g=Math.max(a3,h)
f=Math.min(a4,h+16384)
for(o=J.R(i),e=0;e<a1.length;++e){d=o.j(i,e)
c=a1[e]
m=J.R(d)
b=c.$flags|0
n=g
for(;;){if(!(n<f&&n-h<m.gk(d)))break
a=m.j(d,n-h)
b&2&&A.i(c)
c[n-a3]=a;++n}}case 4:++j
s=3
break
case 5:p.aa(a2,a5,A.c([l-1,k+1],t.t))
q=a1
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$aA,r)},
c6(a,b,c){var s,r=this,q=B.d.a6(a.a,",")+"|"+b.gX()+"|"+c,p=r.Q,o=p.O(0,q)
if(o!=null){++r.ch
p.p(0,q,o)
return A.h9(o,t.I)}p=r.as
s=p.j(0,q)
if(s==null){s=new A.dF(r,c,a,b,q).$0().cB(new A.dG(r,q))
p.p(0,q,s)
p=s}else p=s
return p},
V(){var s=0,r=A.A(t.H),q,p=this,o,n
var $async$V=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:n=p.ay
if(n.gcl()<8){s=1
break}o=t.H
s=3
return A.n(A.dO(B.m,o),$async$V)
case 3:case 4:if(!(p.ax>0&&!p.y)){s=5
break}s=6
return A.n(A.dO(B.D,o),$async$V)
case 6:s=4
break
case 5:n.bn()
case 1:return A.y(q,r)}})
return A.z($async$V,r)},
aa(a,b,c){return this.dc(a,b,c)},
dc(a,b,c){var s=0,r=A.A(t.H),q,p=this,o,n,m,l,k,j
var $async$aa=A.B(function(d,e){if(d===1)return A.x(e,r)
for(;;)switch(s){case 0:o=p.Q,n=a.a,m=t.H,l=a.d,k=0
case 3:if(!(k<2)){s=5
break}j=c[k]
s=6
return A.n(A.dO(B.m,m),$async$aa)
case 6:if(p.y||p.ax>0){s=1
break}if(j<0||j*16384>=l){s=4
break}if(o.ci(B.d.a6(n,",")+"|"+b.gX()+"|"+j)){s=4
break}s=7
return A.n(p.c6(a,b,j),$async$aa)
case 7:case 4:++k
s=3
break
case 5:case 1:return A.y(q,r)}})
return A.z($async$aa,r)},
cW(a,b){var s,r,q,p,o,n=this,m=a.a,l=B.d.a6(m,",")+"|"+b.gX(),k=n.z,j=k.O(0,l)
if(j!=null){k.p(0,l,j)
return j.e?j.d:null}if(!n.cy.Q)return null
for(s=new A.a8(k,k.r,k.e);s.l();){r=s.d
if(!r.e)r.f=!0}k.e5(0,new A.dA())
m=m.length
q=new A.ay(l,a,b,A.hn(m+(b.f!=null?1:0)))
k.p(0,l,q)
m=A.t(k).h("bN<2>")
s=m.h("c5<j.E>")
p=A.bO(new A.c5(new A.bN(k,m),new A.dB(),s),s.h("j.E"))
for(m=n.c,o=0;o<p.length-m;++o)k.O(0,p[o].a)
n.a9(q)
return null},
a9(a){return this.cN(a)},
cN(a){var s=0,r=A.A(t.H),q,p=this,o,n,m,l,k,j,i,h,g,f
var $async$a9=A.B(function(b,c){if(b===1)return A.x(c,r)
for(;;)switch(s){case 0:h=a.b
g=h.d
o=p.x,n=a.c,m=a.d,l=a.a,k=0
case 3:if(!(k<g)){s=5
break}if(a.f||p.y){s=1
break}j=k+16384
i=Math.min(g,j)
f=m
s=6
return A.n(p.a_(h,k,i,n,!1),$async$a9)
case 6:f.dB(c,0,i-k)
if((o.c&4)===0){if(!o.gaD())A.J(o.aq())
o.aM(new A.aH(l,i/g,!1))}s=7
return A.n(p.V(),$async$a9)
case 7:case 4:k=j
s=3
break
case 5:if(a.f||p.y){s=1
break}m.co()
a.e=!0
if((o.c&4)===0)o.v(0,new A.aH(l,1,!0))
case 1:return A.y(q,r)}})
return A.z($async$a9,r)},
aU(a){return this.e3(a)},
e3(a){var s=0,r=A.A(t.M),q,p=2,o=[],n=[],m=this,l
var $async$aU=A.B(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:++m.ax
p=3
s=6
return A.n(m.aG(a),$async$aU)
case 6:l=c
q=l
n=[1]
s=4
break
n.push(5)
s=4
break
case 3:n=[2]
case 4:p=2;--m.ax
s=n.pop()
break
case 5:case 1:return A.y(q,r)
case 2:return A.x(o.at(-1),r)}})
return A.z($async$aU,r)},
aQ(a){return this.dM(a)},
dM(a){var s=0,r=A.A(t.f),q,p=2,o=[],n=[],m=this,l
var $async$aQ=A.B(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:++m.ax
p=3
s=6
return A.n(m.az(a),$async$aQ)
case 6:l=c
q=l
n=[1]
s=4
break
n.push(5)
s=4
break
case 3:n=[2]
case 4:p=2;--m.ax
s=n.pop()
break
case 5:case 1:return A.y(q,r)
case 2:return A.x(o.at(-1),r)}})
return A.z($async$aQ,r)},
aG(a){return this.dd(a)},
dd(a){var s=0,r=A.A(t.M),q,p=this,o,n,m,l,k,j,i,h
var $async$aG=A.B(function(b,c){if(b===1)return A.x(c,r)
for(;;)switch(s){case 0:m=p.bR(a.a)
l=m.c
k=m.b
j=m.d
i=B.a.af(B.c.W((a.b-l)*k-0.000001),0,j)
s=3
return A.n(p.bN(m,i,B.a.af(B.c.W((a.c-l)*k-0.000001),i,j),a.d),$async$aG)
case 3:h=c
j=A.c([],t.b)
for(o=J.W(h),n=p.e;o.l();)j.push(n.cs(o.gm(),!1))
q=new A.d2(l+i/k,k,j)
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$aG,r)},
az(a){return this.d_(a)},
d_(c6){var s=0,r=A.A(t.f),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5
var $async$az=A.B(function(c7,c8){if(c7===1)return A.x(c8,r)
for(;;)switch(s){case 0:b9=p.bR(c6.a)
c0=c6.e
c1=Math.max(1,c6.d)
c2=b9.a
c3=c2.length
c4=c0.f==null
c5=c3+(!c4?1:0)
c3=c6.b
o=b9.c
n=b9.b
m=(c3-o)*n
l=c6.c
k=l-c3
j=Math.max(0,k*n)
i=j/c1
s=i<64?3:4
break
case 3:c2=b9.d
h=B.a.af(B.c.aj(m),0,c2)
s=5
return A.n(p.bN(b9,h,B.a.af(B.c.W((l-o)*n),h,c2),c0),$async$az)
case 5:g=c8
c2=A.c([],t.u)
for(c4=J.a_(g),l=c4.gn(g);l.l();)c2.push(A.iI(l.gm()))
if(i<=2){c3=A.c([],t.i)
for(c4=c4.gn(g);c4.l();)c3.push(new Float32Array(A.aB(c4.gm())))
q=new A.b0(!0,o+h/n,1/n,c3,c3,c2,n,!1,null,null)
s=1
break}o=t.i
l=A.c([],o)
for(f=0;f<c5;++f){e=new Float32Array(c1)
B.i.C(e,0,c1,0/0)
l.push(e)}e=A.c([],o)
for(f=0;f<c5;++f){d=new Float32Array(c1)
B.i.C(d,0,c1,0/0)
e.push(d)}d=c6.f
if(d){c=A.c([],o)
for(f=0;f<c5;++f){b=new Float32Array(c1)
B.i.C(b,0,c1,0/0)
c.push(b)}a=c}else a=null
if(d){o=A.c([],o)
for(f=0;f<c5;++f){c=new Float32Array(c1)
B.i.C(c,0,c1,0/0)
o.push(c)}a0=o}else a0=null
a1=d?new A.ae(0/0,0/0,0/0,0/0,0):null
for(o=a1!=null,f=0;f<c4.gk(g);++f){a2=c4.j(g,f)
a3=l[f]
a4=e[f]
for(d=a2.length,c=a3.$flags|0,b=a4.$flags|0,a5=-1,a6=0;a6<d;++a6){a7=a2[a6]
if(isNaN(a7))continue
a8=B.c.aj((h+a6-m)/i)
if(a8<0||a8>=c1)continue
a9=a3[a8]
if(isNaN(a9)||a7<a9){c&2&&A.i(a3)
a3[a8]=a7}b0=a4[a8]
if(isNaN(b0)||a7>b0){b&2&&A.i(a4)
a4[a8]=a7}if(o){if(a8!==a5){if(a5>=0){b1=a[f]
b2=a1.c
b1.$flags&2&&A.i(b1)
b1[a5]=b2
b2=a0[f]
b1=a1.d
b2.$flags&2&&A.i(b2)
b2[a5]=b1}a1.a=a1.b=a1.c=a1.d=0/0
a1.e=0
a5=a8}a1.bk(a7,a7,a7,0,1)}}if(o&&a5>=0){d=a[f]
c=a1.c
d.$flags&2&&A.i(d)
d[a5]=c
c=a0[f]
d=a1.d
c.$flags&2&&A.i(c)
c[a5]=d}}q=new A.b0(!1,c3,k/c1,l,e,c2,n,!1,a,a0)
s=1
break
case 4:if(!(!c0.gai()&&!c0.gcv()&&c4)){b3=p.cW(b9,c0)
b4=b3==null}else{b3=null
b4=!1}c4=t.i
o=A.c([],c4)
for(f=0;f<c5;++f){l=new Float32Array(c1)
B.i.C(l,0,c1,0/0)
o.push(l)}l=A.c([],c4)
for(f=0;f<c5;++f){e=new Float32Array(c1)
B.i.C(e,0,c1,0/0)
l.push(e)}e=A.c([],t.u)
for(f=0;f<c5;++f)e.push(new A.ae(0/0,0/0,0/0,0/0,0))
b5=new Float64Array(2)
d=c6.f
if(d){c=A.c([],c4)
for(f=0;f<c5;++f){b=new Float32Array(c1)
B.i.C(b,0,c1,0/0)
c.push(b)}a=c}else a=null
if(d){c4=A.c([],c4)
for(f=0;f<c5;++f){d=new Float32Array(c1)
B.i.C(d,0,c1,0/0)
c4.push(d)}a0=c4}else a0=null
b6=new A.dC(i,o,l,c1,m,b5,a,new A.ae(0/0,0/0,0/0,0/0,0),a0,j,e)
for(c4=b3!=null,d=p.cy.r,c=b9.e,f=0;f<c5;++f)if(c4)b6.$4(b3,f,f,0)
else if(f<c2.length){b7=c2[f]
b=b7.a
b1=d[b]
b8=b1==null?null:b1.d
if(b8!=null){b=c.j(0,b)
b.toString
b6.$4(b8,b7.b,f,b)}}q=new A.b0(!1,c3,k/c1,o,l,e,n,b4,a,a0)
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$az,r)}}
A.dH.prototype={
$0(){this.a.r.O(0,this.b)},
$S:1}
A.dF.prototype={
$0(){var s=0,r=A.A(t.I),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d
var $async$$0=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:d=p.a;++d.CW
o=p.b*16384
n=p.c
m=n.d
l=Math.min(m,o+16384)
k=p.d
s=3
return A.n(d.dh(n,o,l,k),$async$$0)
case 3:j=b
i=A.c([],t.b)
for(h=J.W(j),g=d.e;h.l();)i.push(g.cs(h.gm(),!1))
if((d.cy.Q||l+k.ct(n.b)<=m)&&!d.y){n=d.Q
n.p(0,p.e,i)
m=d.at=d.at+B.d.al(i,0,new A.dD())
k=A.t(n).h("a2<1>")
h=d.d
for(;;){if(!(m>h&&n.a>1))break
f=new A.a2(n,k).gn(0)
if(!f.l())A.J(A.a1())
e=f.gm()
m=d.at
g=n.O(0,e)
g.toString
g=m-J.iy(g,0,new A.dE())
d.at=g
m=g}}q=i
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$$0,r)},
$S:31}
A.dD.prototype={
$2(a,b){return a+A.hZ(b)},
$S:4}
A.dE.prototype={
$2(a,b){return a+A.hZ(b)},
$S:4}
A.dG.prototype={
$0(){this.a.as.O(0,this.b)},
$S:1}
A.dA.prototype={
$2(a,b){return b.f},
$S:33}
A.dB.prototype={
$1(a){return a.e},
$S:34}
A.dC.prototype={
$4(a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=a0.a,a2=0
for(;;){s=a2+1
if(!(s<a3.gdZ()&&A.ea(s)<=a1))break
a2=s}r=A.ea(a2)
q=a0.b[a5]
p=a0.c[a5]
for(o=a0.d,n=a0.r,m=n!=null,l=a0.f,k=a0.e,j=q.$flags|0,i=p.$flags|0,h=a0.w,g=a0.x,f=0;f<o;++f){e=k+f*a1-a6
d=B.c.aj(e/r)
c=B.c.W((e+a1)/r)
if(a3.e2(a2,a4,d,c,l)){b=l[0]
j&2&&A.i(q)
q[f]=b
b=l[1]
i&2&&A.i(p)
p[f]=b}if(m){h.a=h.b=h.c=h.d=0/0
h.e=0
a3.cu(0,a2,a4,d,c,h)
b=n[a5]
a=h.c
b.$flags&2&&A.i(b)
b[f]=a
a=g[a5]
b=h.d
a.$flags&2&&A.i(a)
a[f]=b}}a3.cu(0,a2,a4,B.c.aj((k-a6)/r),B.c.W((k+a0.y-a6)/r),a0.z[a5])},
$S:35}
A.d4.prototype={
gk(a){var s=this.b
return s.length===0?0:B.d.gD(s).length}}
A.bv.prototype={
gbw(){var s,r,q,p,o,n,m,l,k
for(s=this.b,r=s.length,q=0,p=0;p<r;++p){o=s[p]
if(o==null)continue
for(n=o.b,m=n.length,l=0;l<m;++l){k=n[l].byteLength
q+=k}}return q+64}}
A.ep.prototype={
gk(a){return this.a.size},
T(a,b){return this.e4(a,b)},
e4(a,b){var s=0,r=A.A(t.gc),q,p=this,o,n
var $async$T=A.B(function(c,d){if(c===1)return A.x(d,r)
for(;;)switch(s){case 0:o=p.a
n=A
s=3
return A.n(A.l_(o.slice(a,B.a.af(a+b,a,o.size)).arrayBuffer(),t.e9),$async$T)
case 3:q=n.he(d,0,null)
s=1
break
case 1:return A.y(q,r)}})
return A.z($async$T,r)},
B(){var s=0,r=A.A(t.H)
var $async$B=A.B(function(a,b){if(a===1)return A.x(b,r)
for(;;)switch(s){case 0:return A.y(null,r)}})
return A.z($async$B,r)}}
A.be.prototype={
cZ(){return"SamplePrecision."+this.b},
cs(a,b){var s=this!==B.k
if(s)return a
return this===B.k?new Float32Array(A.aB(a)):new Float64Array(A.aB(a))}}
A.ae.prototype={
bk(a,b,c,d,e){var s,r,q,p,o,n,m=this
if(e<=0||isNaN(c))return
s=m.e
if(s===0||isNaN(m.c)){m.a=a
m.b=b
m.c=c
m.d=d
m.e=e
return}if(a<m.a)m.a=a
if(b>m.b)m.b=b
r=s+e
q=m.c
p=(q*s+c*e)/r
o=q-p
n=c-p
q=m.d
m.c=p
m.d=Math.sqrt((s*(q*q+o*o)+e*(d*d+n*n))/r)
m.e=r},
i(a){var s=this
return"SignalStats(min "+A.l(s.a)+", max "+A.l(s.b)+", mean "+A.l(s.c)+", std "+A.l(s.d)+", n "+s.e+")"}}
A.c2.prototype={
gk(a){return this.c},
gdZ(){var s=this.b,r=s.length
for(;;){if(!(r>1&&s[r-1].c===0))break;--r}return r},
bZ(){var s=this,r=s.a
B.f.C(s.d,0,r,1/0)
B.f.C(s.e,0,r,-1/0)
B.f.C(s.r,0,r,0)
B.f.C(s.w,0,r,0)
B.P.C(s.x,0,r,0)
s.y=0},
v(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this
for(s=a.a,r=a.f,q=a.r,p=q.$flags|0,o=a.w,n=o.$flags|0,m=a.x,l=m.$flags|0,k=a.e,j=a.d,i=r.$flags|0,h=j.$flags|0,g=k.$flags|0,f=0;f<s;++f){e=a1[f]
if(isNaN(e))continue
d=m[f]
if(d===0){i&2&&A.i(r)
r[f]=e}if(e<j[f]){h&2&&A.i(j)
j[f]=e}if(e>k[f]){g&2&&A.i(k)
k[f]=e}c=e-r[f]
b=q[f]
p&2&&A.i(q)
q[f]=b+c
b=o[f]
n&2&&A.i(o)
o[f]=b+c*c
l&2&&A.i(m)
m[f]=d+1}++a.c
if(++a.y===64)a.bG()},
dB(a,b,c){var s,r,q,p,o=this.a,n=new Float64Array(o)
for(s=b+c,r=J.R(a),q=b;q<s;++q){for(p=0;p<o;++p)n[p]=J.aZ(r.j(a,p),q)
this.v(0,n)}},
bG(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=e.b[0],c=d.br(),b=d.b
for(s=e.a,r=e.r,q=e.w,p=e.d,o=b.$flags|0,n=e.e,m=e.f,l=e.x,k=0;k<s;++k){j=c+k*4
i=l[k]
if(i===0){o&2&&A.i(b)
b[j+3]=0/0
b[j+2]=0/0
b[j+1]=0/0
b[j]=0/0
continue}h=r[k]/i
g=q[k]/i-h*h
f=p[k]
o&2&&A.i(b)
b[j]=f
b[j+1]=n[k]
b[j+2]=m[k]+h
f=g>0?Math.sqrt(g):0
b[j+3]=f}e.bZ()
e.bW(0)},
bW(a){var s,r,q
for(s=this.b;r=s[a].c,B.a.N(r,4)===0;){q=r-4
this.bI(a,q,4,this.c_(a,q,4));++a}},
c_(a,b,c){var s,r=A.ea(a),q=A.c([],t.t)
for(s=0;s<c;++s)q.push(Math.max(0,Math.min(r,this.c-(b+s)*r)))
return q},
bI(a,b,c,d){var s,r,q,p,o,n,m,l,k=this.b,j=a+1
if(k.length===j){s=this.a*4
k.push(new A.cc(s,new Float32Array(s*64)))}r=k[a].b
q=k[j]
p=q.br()
o=new A.ae(0/0,0/0,0/0,0/0,0)
for(k=this.a,n=0;n<k;++n){o.a=o.b=o.c=o.d=0/0
m=o.e=0
for(j=n*4;m<c;++m){l=(b+m)*k*4+j
o.bk(r[l],r[l+1],r[l+2],r[l+3],d[m])}l=p+j
j=q.b
s=o.a
j.$flags&2&&A.i(j)
j[l]=s
j[l+1]=o.b
j[l+2]=o.c
j[l+3]=o.d}},
co(){var s,r,q,p,o,n=this
if(n.z)return
n.z=!0
if(n.y>0)n.bG()
for(s=n.b,r=0;q=s[r].c,q>1;){p=B.a.N(q,4)
if(p!==0){o=q-p
n.bI(r,o,p,n.c_(r,o,p))
q=r+1
if(B.a.N(s[q].c,4)===0)n.bW(q)}++r}},
cu(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k=this.b
if(b>=k.length)return
s=k[b]
if(d<0)d=0
r=s.c
if(e>r)e=r
if(d>=e)return
q=A.ea(b)
p=s.b
o=this.a*4
n=d*o+c*4
for(m=d;m<e;++m,n+=o){l=Math.min(q,this.c-m*q)
if(l<=0)break
f.bk(p[n],p[n+1],p[n+2],p[n+3],l)}},
e2(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i=this.b
if(a>=i.length)return!1
s=i[a]
if(c<0)c=0
r=s.c
if(d>r)d=r
if(c>=d)return!1
q=s.b
p=this.a*4
o=c*p+b*4
for(n=c,m=1/0,l=-1/0;n<d;++n,o+=p){k=q[o]
j=q[o+1]
if(k<m)m=k
if(j>l)l=j}if(m>l)return!1
e.$flags&2&&A.i(e)
e[0]=m
e[1]=l
return!0}}
A.cc.prototype={
br(){var s=this,r=s.a,q=s.c*r,p=s.b,o=p.length
if(q+r>o){r=new Float32Array(o*2)
B.i.G(r,0,q,p)
s.b=r}++s.c
return q}}
A.bu.prototype={
M(a,b){if(b==null)return!1
return b instanceof A.bu&&b.a===this.a&&b.b===this.b},
gt(a){return this.a*1024+this.b},
i(a){return"S"+this.a+":"+this.b}}
A.cA.prototype={
gai(){return this.a>0||this.b>0},
gcv(){if(!this.c){var s=this.e
s=s!=null&&s.length!==0}else s=!0
return s},
ct(a){var s,r,q
if(!this.gai())return 0
s=this.a
if(s>0){r=5/s
q=r>5?r:5}else q=2
return B.c.W(q*a)},
gX(){var s,r,q=this,p=q.d,o=A.bO(p,A.t(p).c)
B.d.bx(o)
p=A.c([],t.t)
s=q.e
if(s!=null)B.d.dA(p,s)
B.d.bx(p)
s=B.d.a6(o,",")
p=B.d.a6(p,",")
r=q.f
r=r==null?null:B.d.a6(r,",")
return"hp="+A.l(q.a)+";n="+A.l(q.b)+";ref="+q.c+";ex="+s+";refof="+p+";mean="+A.l(r)},
M(a,b){if(b==null)return!1
return b instanceof A.cA&&b.gX()===this.gX()},
gt(a){return B.b.gt(this.gX())},
i(a){return"DerivedSpec("+this.gX()+")"}}
A.dL.prototype={}
A.b0.prototype={
gk(a){var s=this.d
return s.length===0?0:B.d.gD(s).length}}
A.e5.prototype={}
A.d2.prototype={
gk(a){var s=this.c
return s.length===0?0:J.aD(B.d.gD(s))}}
A.aH.prototype={}
A.aM.prototype={
gk(a){return this.b},
sk(a,b){A.J(A.ai("Unmodifiable list"))},
j(a,b){var s=this.b
if(0>b||b>=s)A.J(A.b4(b,s,this,null,"index"))
return this.a[b]},
p(a,b,c){return A.J(A.ai("Unmodifiable list"))}};(function aliases(){var s=J.ar.prototype
s.cG=s.i
s=A.k.prototype
s.bz=s.J})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_0,q=hunkHelpers._static_1,p=hunkHelpers._instance_2u,o=hunkHelpers._instance_0u
s(J,"k6","iX",36)
r(A,"kj","jc",7)
q(A,"kD","jr",3)
q(A,"kE","js",3)
q(A,"kF","jt",3)
r(A,"hY","ku",0)
s(A,"kH","km",6)
r(A,"kG","kl",0)
p(A.o.prototype,"gcQ","cR",6)
o(A.ca.prototype,"gd6","d7",0)
o(A.bP.prototype,"gd4","d5",0)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.f,null)
q(A.f,[A.fA,J.p,A.bY,J.cu,A.j,A.cy,A.v,A.b7,A.cS,A.d8,A.d3,A.cC,A.bA,A.bw,A.aG,A.ef,A.e2,A.bz,A.ck,A.b9,A.dU,A.bM,A.a8,A.cQ,A.dS,A.eK,A.eQ,A.a3,A.di,A.dq,A.eM,A.d9,A.dp,A.X,A.bh,A.dc,A.db,A.dd,A.az,A.o,A.da,A.dg,A.et,A.dk,A.ca,A.dm,A.ei,A.bf,A.eJ,A.dj,A.k,A.eR,A.ap,A.ev,A.cY,A.bZ,A.ew,A.dN,A.P,A.D,A.dn,A.bg,A.bi,A.e1,A.cJ,A.dz,A.b3,A.bF,A.cK,A.aq,A.ci,A.bG,A.bE,A.dl,A.dR,A.es,A.dQ,A.cG,A.ed,A.eb,A.ec,A.cx,A.dK,A.bt,A.d7,A.cD,A.cB,A.a7,A.d1,A.cH,A.cI,A.b6,A.dX,A.b8,A.au,A.eH,A.ay,A.d4,A.bv,A.ep,A.ae,A.c2,A.cc,A.bu,A.cA,A.dL,A.b0,A.e5,A.d2,A.aH])
q(J.p,[J.cN,J.bI,J.bJ,J.aK,J.aL,J.b5,J.aJ])
q(J.bJ,[J.ar,J.h,A.bb,A.bR])
q(J.ar,[J.cZ,J.bj,J.ab])
r(J.cM,A.bY)
r(J.dT,J.h)
q(J.b5,[J.bH,J.cO])
q(A.j,[A.ax,A.e,A.aN,A.c5,A.af,A.bk])
q(A.ax,[A.aF,A.cq])
r(A.cb,A.aF)
r(A.c8,A.cq)
r(A.bs,A.c8)
q(A.v,[A.bL,A.ag,A.cP,A.d6,A.d0,A.dh,A.cv,A.a0,A.c4,A.d5,A.av,A.cz])
q(A.e,[A.as,A.by,A.a2,A.bN,A.ad])
r(A.c0,A.as)
r(A.bx,A.aN)
r(A.b_,A.af)
r(A.bC,A.bw)
q(A.aG,[A.dI,A.dJ,A.ee,A.f7,A.f9,A.em,A.el,A.eW,A.eF,A.e8,A.e_,A.fc,A.fd,A.fp,A.fm,A.fn,A.fo,A.fi,A.fj,A.fk,A.dB,A.dC])
q(A.dI,[A.e3,A.en,A.eo,A.eN,A.dP,A.ex,A.eB,A.eA,A.ez,A.ey,A.eE,A.eD,A.eC,A.e9,A.er,A.eq,A.eL,A.ek,A.ej,A.f1,A.eT,A.eS,A.dV,A.fl,A.fe,A.ff,A.fg,A.eY,A.f0,A.dZ,A.dH,A.dF,A.dG])
r(A.bU,A.ag)
q(A.ee,[A.e7,A.br])
r(A.ac,A.b9)
r(A.bK,A.ac)
q(A.dJ,[A.f8,A.eX,A.f2,A.eG,A.e0,A.fh,A.e6,A.dD,A.dE,A.dA])
r(A.ba,A.bb)
q(A.bR,[A.cT,A.bc])
q(A.bc,[A.ce,A.cg])
r(A.cf,A.ce)
r(A.at,A.cf)
r(A.ch,A.cg)
r(A.T,A.ch)
q(A.at,[A.aO,A.aP])
q(A.T,[A.cU,A.bQ,A.cV,A.cW,A.cX,A.bS,A.bT])
r(A.cm,A.dh)
r(A.cl,A.bh)
r(A.c9,A.cl)
r(A.aw,A.c9)
r(A.de,A.dc)
r(A.c7,A.de)
r(A.c6,A.db)
r(A.aj,A.dd)
q(A.dg,[A.df,A.eu])
r(A.cj,A.bf)
r(A.cd,A.cj)
q(A.a0,[A.bX,A.cL])
r(A.bP,A.dz)
q(A.a7,[A.aI,A.b2,A.b1,A.bD])
r(A.be,A.ev)
r(A.aM,A.k)
s(A.cq,A.k)
s(A.ce,A.k)
s(A.cf,A.bA)
s(A.cg,A.k)
s(A.ch,A.bA)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{b:"int",q:"double",ao:"num",I:"String",aW:"bool",D:"Null",d:"List",f:"Object",O:"Map",u:"JSObject"},mangledNames:{},types:["~()","D()","~(@)","~(~())","b(b,d<q>)","D(@)","~(f,a4)","b()","@()","G<O<I,f?>>()","D(f,a4)","D(~())","@(@,I)","~(f?,f?)","@(I)","aW()","~(b{body:f?,id:b?})","G<~>(u)","~(aq)","~(aH)","~(b,G<f?>())","~(f?)","~(f)","D(u)","@(@)","D(@,a4)","G<D>()","c3()","d<b>()","b8()","b(b,au)","G<d<d<q>>>()","~(b,@)","aW(I,ay)","aW(ay)","~(c2,b,b,b)","b(@,@)","O<f?,f?>()"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti")}
A.jK(v.typeUniverse,JSON.parse('{"cZ":"ar","bj":"ar","ab":"ar","ld":"bb","h":{"d":["1"],"e":["1"],"p":[],"u":[]},"cN":{"p":[],"r":[]},"bI":{"p":[],"D":[],"r":[]},"bJ":{"p":[],"u":[]},"ar":{"p":[],"u":[]},"aK":{"p":[]},"aL":{"p":[]},"cM":{"bY":[]},"dT":{"h":["1"],"d":["1"],"e":["1"],"p":[],"u":[]},"b5":{"q":[],"ao":[],"p":[]},"bH":{"q":[],"b":[],"ao":[],"p":[],"r":[]},"cO":{"q":[],"ao":[],"p":[],"r":[]},"aJ":{"I":[],"p":[],"r":[]},"ax":{"j":["2"]},"aF":{"ax":["1","2"],"j":["2"],"j.E":"2"},"cb":{"aF":["1","2"],"ax":["1","2"],"e":["2"],"j":["2"],"j.E":"2"},"c8":{"k":["2"],"d":["2"],"ax":["1","2"],"e":["2"],"j":["2"]},"bs":{"c8":["1","2"],"k":["2"],"d":["2"],"ax":["1","2"],"e":["2"],"j":["2"],"k.E":"2","j.E":"2"},"bL":{"v":[]},"e":{"j":["1"]},"as":{"e":["1"],"j":["1"]},"c0":{"as":["1"],"e":["1"],"j":["1"],"j.E":"1","as.E":"1"},"aN":{"j":["2"],"j.E":"2"},"bx":{"aN":["1","2"],"e":["2"],"j":["2"],"j.E":"2"},"c5":{"j":["1"],"j.E":"1"},"af":{"j":["1"],"j.E":"1"},"b_":{"af":["1"],"e":["1"],"j":["1"],"j.E":"1"},"by":{"e":["1"],"j":["1"],"j.E":"1"},"bw":{"O":["1","2"]},"bC":{"bw":["1","2"],"O":["1","2"]},"bU":{"ag":[],"v":[]},"cP":{"v":[]},"d6":{"v":[]},"ck":{"a4":[]},"d0":{"v":[]},"ac":{"b9":["1","2"],"O":["1","2"]},"a2":{"e":["1"],"j":["1"],"j.E":"1"},"bN":{"e":["1"],"j":["1"],"j.E":"1"},"ad":{"e":["P<1,2>"],"j":["P<1,2>"],"j.E":"P<1,2>"},"bK":{"ac":["1","2"],"b9":["1","2"],"O":["1","2"]},"ba":{"p":[],"u":[],"r":[]},"bb":{"p":[],"u":[],"r":[]},"bR":{"p":[],"u":[],"C":[]},"cT":{"p":[],"u":[],"C":[],"r":[]},"bc":{"S":["1"],"p":[],"u":[],"C":[]},"at":{"k":["q"],"d":["q"],"S":["q"],"e":["q"],"p":[],"u":[],"C":[]},"T":{"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[]},"aO":{"at":[],"cE":[],"k":["q"],"d":["q"],"S":["q"],"e":["q"],"p":[],"u":[],"C":[],"r":[],"k.E":"q"},"aP":{"at":[],"bB":[],"k":["q"],"d":["q"],"S":["q"],"e":["q"],"p":[],"u":[],"C":[],"r":[],"k.E":"q"},"cU":{"T":[],"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[],"r":[],"k.E":"b"},"bQ":{"T":[],"fv":[],"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[],"r":[],"k.E":"b"},"cV":{"T":[],"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[],"r":[],"k.E":"b"},"cW":{"T":[],"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[],"r":[],"k.E":"b"},"cX":{"T":[],"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[],"r":[],"k.E":"b"},"bS":{"T":[],"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[],"r":[],"k.E":"b"},"bT":{"T":[],"c3":[],"k":["b"],"d":["b"],"S":["b"],"e":["b"],"p":[],"u":[],"C":[],"r":[],"k.E":"b"},"dh":{"v":[]},"cm":{"ag":[],"v":[]},"bk":{"j":["1"],"j.E":"1"},"X":{"v":[]},"aw":{"bh":["1"]},"c6":{"db":["1"]},"aj":{"dd":["1"]},"o":{"G":["1"]},"c9":{"bh":["1"]},"cl":{"bh":["1"]},"cd":{"bf":["1"],"e":["1"]},"k":{"d":["1"],"e":["1"]},"b9":{"O":["1","2"]},"bf":{"e":["1"]},"cj":{"bf":["1"],"e":["1"]},"q":{"ao":[]},"b":{"ao":[]},"d":{"e":["1"]},"cv":{"v":[]},"ag":{"v":[]},"a0":{"v":[]},"bX":{"v":[]},"cL":{"v":[]},"c4":{"v":[]},"d5":{"v":[]},"av":{"v":[]},"cz":{"v":[]},"cY":{"v":[]},"bZ":{"v":[]},"dn":{"a4":[]},"b3":{"hl":[]},"aI":{"a7":[]},"b2":{"a7":[]},"b1":{"a7":[]},"bD":{"a7":[]},"aM":{"k":["1"],"d":["1"],"e":["1"],"k.E":"1"},"iH":{"C":[]},"iU":{"d":["b"],"e":["b"],"C":[]},"c3":{"d":["b"],"e":["b"],"C":[]},"jp":{"d":["b"],"e":["b"],"C":[]},"iT":{"d":["b"],"e":["b"],"C":[]},"jn":{"d":["b"],"e":["b"],"C":[]},"fv":{"d":["b"],"e":["b"],"C":[]},"jo":{"d":["b"],"e":["b"],"C":[]},"cE":{"d":["q"],"e":["q"],"C":[]},"bB":{"d":["q"],"e":["q"],"C":[]}}'))
A.jJ(v.typeUniverse,JSON.parse('{"d8":1,"d3":1,"cC":1,"bA":1,"cq":2,"bM":1,"a8":1,"bc":1,"dp":1,"c9":1,"de":1,"dc":1,"cl":1,"dg":1,"df":1,"dk":1,"ca":1,"dm":1,"cj":1}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type"}
var t=(function rtii(){var s=A.ds
return{c:s("bv"),gL:s("aH"),O:s("e<@>"),f:s("b0"),C:s("v"),gu:s("cD"),A:s("cE"),q:s("bB"),b8:s("lb"),gK:s("G<bv>"),W:s("G<d<d<q>>>"),dL:s("cG"),eJ:s("a7"),Y:s("aq"),a_:s("cK"),dm:s("b3"),gd:s("p"),b2:s("h<cx>"),fn:s("h<bt>"),fW:s("h<bu>"),aH:s("h<cB>"),i:s("h<cE>"),w:s("h<bB>"),Z:s("h<a7>"),dV:s("h<bE>"),dC:s("h<bF>"),b:s("h<d<q>>"),gz:s("h<d<f?>>"),dd:s("h<d<ao>>"),d:s("h<O<I,f?>>"),G:s("h<d1>"),u:s("h<ae>"),c1:s("h<au>"),s:s("h<I>"),h:s("h<d7>"),p:s("h<cc>"),v:s("h<q>"),gn:s("h<@>"),t:s("h<b>"),r:s("h<f?>"),bg:s("h<d4?>"),a:s("h<ao>"),T:s("bI"),m:s("u"),g:s("ab"),aU:s("S<@>"),e_:s("aM<a7>"),e:s("aM<bF>"),E:s("d<bB>"),I:s("d<d<q>>"),dy:s("d<I>"),j:s("d<@>"),bW:s("d<b>"),ee:s("d<f?>"),gS:s("bP"),L:s("b8"),eO:s("O<@,@>"),J:s("O<I,f?>"),F:s("O<f?,f?>"),e9:s("ba"),al:s("aO"),_:s("aP"),d4:s("at"),eB:s("T"),P:s("D"),K:s("f"),gT:s("le"),gb:s("d1"),ge:s("be"),M:s("d2"),l:s("a4"),dw:s("hl"),N:s("I"),R:s("r"),eK:s("ag"),ak:s("C"),gc:s("c3"),o:s("bj"),gQ:s("aj<aq>"),ez:s("aj<~>"),g4:s("ay"),bN:s("o<aq>"),eI:s("o<@>"),fJ:s("o<b>"),D:s("o<~>"),y:s("aW"),V:s("q"),z:s("@"),x:s("@(f)"),Q:s("@(f,a4)"),S:s("b"),eH:s("G<D>?"),U:s("bG?"),an:s("u?"),c0:s("d<d<q>>?"),X:s("f?"),B:s("lf?"),dk:s("I?"),cL:s("ci?"),c2:s("dl?"),fQ:s("aW?"),cD:s("q?"),h6:s("b?"),cg:s("ao?"),n:s("ao"),H:s("~"),d5:s("~(f)"),k:s("~(f,a4)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.G=J.p.prototype
B.d=J.h.prototype
B.a=J.bH.prototype
B.c=J.b5.prototype
B.b=J.aJ.prototype
B.H=J.ab.prototype
B.I=J.bJ.prototype
B.i=A.aO.prototype
B.f=A.aP.prototype
B.P=A.bQ.prototype
B.j=A.bT.prototype
B.t=J.cZ.prototype
B.p=J.bj.prototype
B.u=new A.cC()
B.q=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.v=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.A=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.w=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.z=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.y=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.x=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.r=function(hooks) { return hooks; }

B.B=new A.cY()
B.h=new A.ei()
B.C=new A.et()
B.l=new A.dn()
B.m=new A.ap(0)
B.D=new A.ap(1000)
B.a1=new A.ap(5e4)
B.a3=s([],t.G)
B.M=s([],t.Z)
B.F=new A.cH(B.M)
B.E=new A.ap(12e3)
B.o=new A.be(0,"exact")
B.a2=new A.cJ(262144,268435456,4,B.E,33554432,B.o)
B.n=new A.b6("INFO",800)
B.J=new A.b6("SEVERE",1000)
B.e=new A.b6("WARNING",900)
B.k=new A.be(1,"compact")
B.K=s([B.o,B.k],A.ds("h<be>"))
B.L=s([],t.b)
B.N=s(["SU","AS","SS","DF","0S","1S","2S","3S","4S","5S","6S","7S"],t.s)
B.O=new A.bC([1,"Buffer overflow - format: E1_<port_idx><lost_samples>. <port_idx>: Extension port index [ASCII, decimal, 1 char]. <lost_samples>: Number of lost samples [ASCII, decimal, 8 chars]",2,"Bus comm. error - format: E2_<port_idx>. <port_idx>: Extension port index [ASCII, decimal, 1 char]",10,"Command not recognized.",11,"Currently not accepting configuration command.",12,"The command is only accepted in the config.txt file.",13,"The command is not accepted while logging to the SD card.",14,"The command is not accepted while sampling.",20,"Extension port not initialized.",21,"Extension board not enabled.",30,"USB CDC RX buffer overflow.",31,"USB MSC active.",40,"Data file could not be created, ffat file creating failed.",41,"Data file could not be created, because USB MSC is active.",50,"Time not formatted correctly.",51,"Date not formatted correctly.",60,"Buffer overflow - format: E60_<port_idx><adc_idx><ain_idx>. <port_idx>: Extension port index [ASCII, decimal, 1 char]. <adc_idx>: ADC index, 0 or 1 for ADC0 and ADC1, respectively. [ASCII, hexadecimal]. <ain_idx>: ADC input index (ain). [ASCII, hexadecimal]"],A.ds("bC<b,I>"))
B.Q=A.a5("l8")
B.R=A.a5("iH")
B.S=A.a5("cE")
B.T=A.a5("bB")
B.U=A.a5("iT")
B.V=A.a5("fv")
B.W=A.a5("iU")
B.X=A.a5("u")
B.Y=A.a5("jn")
B.Z=A.a5("jo")
B.a_=A.a5("jp")
B.a0=A.a5("c3")})();(function staticFields(){$.eI=null
$.aV=A.c([],A.ds("h<f>"))
$.hf=null
$.e4=0
$.bW=A.kj()
$.h4=null
$.h3=null
$.i0=null
$.hX=null
$.i4=null
$.f3=null
$.fa=null
$.fT=null
$.bl=null
$.cs=null
$.ct=null
$.fN=!1
$.m=B.h
$.hd=0
$.j6=A.K(t.N,t.L)})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"la","i9",()=>A.f5("_$dart_dartClosure"))
s($,"l9","fX",()=>A.f5("_$dart_dartClosure_dartJSInterop"))
s($,"lB","is",()=>A.c([new J.cM()],A.ds("h<bY>")))
s($,"li","ia",()=>A.ah(A.eg({
toString:function(){return"$receiver$"}})))
s($,"lj","ib",()=>A.ah(A.eg({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"lk","ic",()=>A.ah(A.eg(null)))
s($,"ll","id",()=>A.ah(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"lo","ih",()=>A.ah(A.eg(void 0)))
s($,"lp","ii",()=>A.ah(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"ln","ig",()=>A.ah(A.hp(null)))
s($,"lm","ie",()=>A.ah(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"lr","ik",()=>A.ah(A.hp(void 0)))
s($,"lq","ij",()=>A.ah(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"ls","fZ",()=>A.jq())
s($,"lv","io",()=>A.jb(4096))
s($,"lt","il",()=>new A.eT().$0())
s($,"lu","im",()=>new A.eS().$0())
s($,"lg","dt",()=>{A.je()
return $.e4})
s($,"lz","ir",()=>A.cr(A.iY(A.kR(),"Object")))
s($,"ly","w",()=>A.dY("libhyperscanner.config"))
s($,"lw","ip",()=>A.ji("^[+-]?(?:\\d+\\.?\\d*|\\.\\d+)(?:[eE][+-]?\\d+)?"))
s($,"lx","iq",()=>new A.eY().$0())
s($,"lA","du",()=>new A.f0().$0())
s($,"lc","fY",()=>A.dY(""))})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.bb,ArrayBuffer:A.ba,ArrayBufferView:A.bR,DataView:A.cT,Float32Array:A.aO,Float64Array:A.aP,Int16Array:A.cU,Int32Array:A.bQ,Int8Array:A.cV,Uint16Array:A.cW,Uint32Array:A.cX,Uint8ClampedArray:A.bS,CanvasPixelArray:A.bS,Uint8Array:A.bT})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.bc.$nativeSuperclassTag="ArrayBufferView"
A.ce.$nativeSuperclassTag="ArrayBufferView"
A.cf.$nativeSuperclassTag="ArrayBufferView"
A.at.$nativeSuperclassTag="ArrayBufferView"
A.cg.$nativeSuperclassTag="ArrayBufferView"
A.ch.$nativeSuperclassTag="ArrayBufferView"
A.T.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$0=function(){return this()}
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$6=function(a,b,c,d,e,f){return this(a,b,c,d,e,f)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.kY
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()
//# sourceMappingURL=hsd_worker.js.map
