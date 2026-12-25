declare math: {
  abs: (x: number) -> number,
  acos: (x: number) -> number,
  asin: (x: number) -> number,
  atan: (y: number, x: number?) -> number,
  ceil: (x: number) -> number,
  cos: (x: number) -> number,
  deg: (x: number) -> number,
  exp: (x: number) -> number,
  floor: (x: number) -> number,
  fmod: (x: number, y: number) -> number,
  huge: number,
  log: (x: number, base: number?) -> number,
  max: (x: number, ...number) -> number,
  maxinteger: number,
  min: (x: number, ...number) -> number,
  mininteger: number,
  modf: (x: number) -> (number, number),
  pi: number,
  rad: (x: number) -> number,
  random: (low: number?, high: number?) -> number,
  sin: (x: number) -> number,
  sqrt: (x: number) -> number,
  tan: (x: number) -> number,
  tointeger: (x: any) -> number?,
  type: (x: any) -> string?,
  ult: (a: number, b: number) -> boolean,
}
declare function _tableremove<T>(list: {T}, at: number?): T
declare function _stringrep(text: string, times: number, between: string?): string
declare function scene(name: string, body: () -> ()): ()
declare function check(what: string, holds: any, saw: any): ()
declare function errors(): {string}
