module Md5

open System
open System.Security.Cryptography
open System.Text

let hex (text: string) =
    text |> Encoding.UTF8.GetBytes |> MD5.HashData |> Convert.ToHexStringLower
