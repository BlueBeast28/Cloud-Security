export function response(statusCode,data,origin){return {statusCode,headers:{'Content-Type':'application/json','Cache-Control':'no-store','X-Content-Type-Options':'nosniff','Access-Control-Allow-Origin':origin,'Vary':'Origin'},body:JSON.stringify(data)};}
export const ok=(data,origin,status=200)=>response(status,{success:true,data},origin);
