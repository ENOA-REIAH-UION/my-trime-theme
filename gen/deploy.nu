#!/usr/bin/env nu

def main [
    destination: string = "/storage/emulated/0/Android/data/com.osfans.trime/files/rime"
] {
    let git_root = (^git rev-parse --show-toplevel | str trim)

    let sources = (
        ["backgrounds", "fonts"]
        | each {|name| $git_root | path join $name }
        | append (glob ($git_root | path join "*.yaml"))
    )

    print $"部署配置到: ($destination)"

    let copy_args = ($sources | each {|path| $"'($path)'"} | str join " ")

    let command = $"mkdir -p '($destination)' && cp -rf ($copy_args) '($destination)' && find '($destination)' -type d -exec chmod 2770 {} + && find '($destination)' -type f -exec chmod 660 {} +"

    let result = (^su -c $command | complete)

    if $result.exit_code != 0 {
        print $result.stderr
        error make { msg: "配置部署失败" }
    }

}
