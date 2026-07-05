#!/bin/sh

# POSIX sh (was #!/bin/ash with [[ ]]): this script is mounted into and run
# inside each runtime container, and not every runtime is Alpine. The L4YAML
# (`lean`) runtime is Debian-based, whose /bin/sh is dash and has no /bin/ash
# and no [[ ]]. Plain `[ ]` + `if cmd; then` run identically under busybox ash
# (the Alpine runtimes) and dash, so a single script now serves both.

#set -x

if [ ! -d /yaml-test-suite-data ]; then
    echo "/yaml-test-suite-data needed"
    exit 1
fi

view="$1"

cd /yaml-test-suite-data || exit 1

if [ ! -d /matrix/tmp ]; then
    echo "/matrix/tmp does not exist"
    exit 1
fi

runview() {
    id=$1
    subid=$2
    input=$id
    name=$id
    [ -n "$subid" ] && name="$id:$subid"
    [ -n "$subid" ] && input=$subid
    printf 'Running %s   \r' "$name"
    # echo "timeout 3 $view < $id/in.yaml > /matrix/tmp/$id.error 2>&1"
    touch "/matrix/tmp/$name.error"
    if timeout 3 $view < "$input/in.yaml" > "/matrix/tmp/$name.stdout" 2>"/matrix/tmp/$name.stderr"; then
        rm "/matrix/tmp/$name.error"
    fi
    [ -f core ] && rm core
    return 0
}

echo "Running tests in docker..."
for id in [A-Z0-9]*
#for id in 229Q
do
    if [ -f "$id/in.yaml" ]; then
        runview "$id" ""
    else
        cd "$id" || continue
        for subid in [0-9][0-9]*; do
            runview "$id" "$subid"
        done
        cd ..
    fi
done
echo "Done           "
