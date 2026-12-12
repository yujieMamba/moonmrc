import json, math, struct
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]

def fixture(mode, endian):
    order = '<' if endian == 'Little' else '>'
    formats = {0:'b',1:'h',2:'f',6:'H',12:'e'}
    values = [i + 1 if mode == 6 else (i - 5) * (0.125 if mode in (2,12) else 1) for i in range(12)]
    data = bytearray(1028)
    def ints(offset, seq): struct.pack_into(order + 'i' * len(seq), data, offset, *seq)
    def reals(offset, seq): struct.pack_into(order + 'f' * len(seq), data, offset, *seq)
    ints(0,[3,2,2,mode,-1,2,0,3,4,5])
    reals(40,[6,8,10,80,100,110])
    ints(64,[3,1,2])
    reals(76,[min(values),max(values),sum(values)/12])
    ints(88,[1,4])
    data[104:108] = b'TEST'
    ints(108,[20141 if mode == 12 else 20140])
    reals(196,[1,-2,3])
    data[208:212]=b'MAP '
    data[212:216]=bytes([68,68,0,0] if endian == 'Little' else [17,17,0,0])
    mean=sum(values)/12
    reals(216,[math.sqrt(sum((v-mean)**2 for v in values)/12)])
    ints(220,[1])
    data[224:238]=b'Python fixture'
    data[1024:1028]=b'abcd'
    data.extend(struct.pack(order+formats[mode]*12,*values))
    return bytes(data),values

def literal(data):
    return 'b"' + ''.join(chr(92) + 'x%02x' % byte for byte in data) + '"'

def main():
    tests=[]
    alpha,beta,gamma=[math.radians(v) for v in (80,100,110)]
    cy=(math.cos(alpha)-math.cos(beta)*math.cos(gamma))/math.sin(gamma)
    matrix=[[6,0,0],[8*math.cos(gamma),8*math.sin(gamma),0],[10*math.cos(beta),10*cy,10*math.sqrt(1-math.cos(beta)**2-cy**2)]]
    frac=[2.5/3,1/4,-0.75/5]
    expected=[origin+sum(frac[j]*matrix[j][i] for j in range(3)) for i,origin in enumerate((1,-2,3))]
    for mode in (0,1,2,6,12):
        for endian in ('Little','Big'):
            data,values=fixture(mode,endian)
            tests.append('test "independent Python struct mode %d %s" {\n' % (mode,endian)+
                '  let m = read_mrc('+literal(data)+')\n'+
                '  assert_eq(m.grid.values(), ['+','.join(str(float(v)) for v in values)+'])\n'+
                '  assert_eq(m.header.axes(),[3,1,2])\n'+
                '  assert_eq(m.header.starts(),[-1,2,0])\n'+
                '  assert_eq(m.header.extended(),b"abcd")\n'+
                '  let actual = m.header.world([0.25,0.5,1.0])\n'+
                '  let expected = ['+','.join(format(v,'.13f') for v in expected)+']\n'+
                '  for i = 0; i < 3; i = i + 1 { assert_true((actual[i]-expected[i]).abs() < 1.0e-10) }\n'+
                '  assert_true(audit_mrc(write_mrc(m)).statistics_match)\n}\n')
    with (ROOT/'oracle_fixtures_wbtest.mbt').open('w',encoding='utf-8',newline='\n') as stream: stream.write('\n'.join(tests))
    metrics={'python_struct_fixtures':10,'voxel_comparisons':120,'coordinate_comparisons':30,'mode_ids':[0,1,2,6,12],'byte_orders':['Little','Big'],'method':'independent struct byte layout plus analytic cell-basis equations; no MoonBit invocation'}
    with (ROOT/'docs'/'oracle-metrics.json').open('w',encoding='utf-8',newline='\n') as stream: json.dump(metrics,stream,indent=2);stream.write('\n')
    print(json.dumps(metrics))

if __name__ == '__main__': main()
