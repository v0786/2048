import path from 'node:path';
import {pathToFileURL} from 'node:url';
const root=process.env.OPENGAME_ROOT||'/tmp/opengame';
const {dispatchGameTool}=await import(pathToFileURL(path.join(root,'game-projects.ts')).href);
const [name,payload]=process.argv.slice(2);
const result=await dispatchGameTool(name,JSON.parse(payload||'{}'),path.resolve('opengame-workspace'),root);
console.log(JSON.stringify(result,null,2));
