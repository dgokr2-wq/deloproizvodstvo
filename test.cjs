const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
const code=fs.readFileSync(__dirname+'/index.html','utf8').split('<script>')[1].split('</script>')[0]
const fields={}
const document={getElementById:id=>fields[id]??={selectedIndex:0,value:''}}
const box={document,FormData:class{constructor(el){this.get=k=>el[k]}},assert,console}
vm.runInNewContext(code+`
assert($('rows').innerHTML.includes('ВХ-0128/26'))
$('query').value='ритм';rows();assert(!$('rows').innerHTML.includes('Меридиан'))
create();register({preventDefault(){},target:{topic:'<пример>',sender:'А'}})
assert($('view').innerHTML.includes('&lt;пример&gt;'))
const d=current
assert.equal(d.state,0)
assert.throws(()=>step(d,2,'assign','проверить','2099-12-10T12:00'))
assert.throws(()=>step(d,1,'assign','проверить','2001-12-10T12:00'))
$('role').selectedIndex=1;draw();$('value').value='проверить';$('due').value='2099-12-10T12:00';act('assign');assert.equal(d.state,1)
assert.throws(()=>step(d,2,'submit','  '))
$('role').selectedIndex=2;draw();$('value').value='версия 1';act('submit');assert.equal(d.state,2)
assert.throws(()=>step(d,1,'return',''))
$('role').selectedIndex=1;draw();$('value').value='уточнить сумму';act('return');assert.equal(d.state,1)
$('role').selectedIndex=2;draw();$('value').value='версия 2';act('submit')
$('role').selectedIndex=1;draw();act('approve');assert.equal(d.state,3)
$('role').selectedIndex=0;draw();$('value').value='03-12';act('file');assert.equal(d.state,4)
assert.equal(d.hist.length,7);assert.throws(()=>step(d,0,'file','01-08'))
console.log('OK',d.id,d.file,d.hist.length)
`,box)
