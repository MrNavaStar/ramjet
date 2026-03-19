use std::process::{Command, Stdio};
use std::{thread, time::Duration};
use nix::mount::{mount, MsFlags};
use nix::sys::wait::{waitpid, WaitPidFlag};
use nix::unistd::Pid;
use std::fs;

fn run(cmd: &str, args: &[&str]) {
    let status = Command::new(cmd)
        .args(args)
        .stdin(Stdio::inherit())
        .stdout(Stdio::inherit())
        .stderr(Stdio::inherit())
        .status()
        .expect("failed to execute");

    if !status.success() {
        panic!("command failed: {}", cmd);
    }
}

fn spawn(cmd: &str, args: &[&str]) {
    Command::new(cmd)
        .args(args)
        .spawn()
        .expect("failed to spawn");
}

fn mkdir(path: &str) {
    fs::create_dir_all(path).unwrap();
}

fn main() {
    println!("init: starting ramjet");

    // --- mount filesystems ---
    mkdir("/proc");
    mount(Some("proc"), "/proc", Some("proc"), MsFlags::empty(), None::<&str>).unwrap();

    mkdir("/sys");
    mount(Some("sysfs"), "/sys", Some("sysfs"), MsFlags::empty(), None::<&str>).unwrap();

    mkdir("/dev");
    mount(Some("devtmpfs"), "/dev", Some("devtmpfs"), MsFlags::empty(), None::<&str>).unwrap();

    mkdir("/run");
    mount(Some("tmpfs"), "/run", Some("tmpfs"), MsFlags::empty(), None::<&str>).unwrap();

    mkdir("/tmp");
    mount(Some("tmpfs"), "/tmp", Some("tmpfs"), MsFlags::empty(), None::<&str>).unwrap();

    // cgroups v2
    mkdir("/sys/fs/cgroup");
    mount(Some("none"), "/sys/fs/cgroup", Some("cgroup2"), MsFlags::empty(), None::<&str>).unwrap();

    // --- reap zombies ---
    loop {
        match waitpid(Pid::from_raw(-1), Some(WaitPidFlag::empty())) {
            Ok(_) => {}
            Err(e) => eprintln!("wait error: {}", e),
        }
    }
}