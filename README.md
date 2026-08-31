# Internet-wide scans

## Description
This project is about performing Internet-wide scans with purpose to study domains that do not want to be scanned and hence, build a list with the IP range that should be blocked from scans.  

## Installation
Before using this project, you must install the following dependencies:  

* Podman

## Usage
The following steps are meant for MacOS users, after fresh install of podman.
Initialize your VM by:
```shell
podman init
```

Make sure that your podman VM is configured to run application that requires super user:
```shell
podman machine set --rootful
```

And starting the VM will make it possible to build and run our container:
```shell
podman machine start
```

Following podman's instruction to use Docker API:
```shell
sudo /opt/homebrew/Cellar/podman/4.3.1/bin/podman-mac-helper install
podman machine stop; podman machine start
```

**From now on, MacOS and Linux users must do the same.**
First, build the allowlist used in the scanner.  

```shell
./build_allowlist.sh
```

Then run it as follows:  
```shell
./run_allowlist.sh
```

To build the scanner, export MINIO_ACCESS_USER and MINIO_ACCESS_PASSWORD. Then, execute:  
```shell
./build_scanner.sh
```

To run the container, execute:  
```shell
./run_scanner.sh
```

To stop the container, first identify the container name:  
```shell
podman container ls -a
```

Then, you can just stop by doing:  
```shell
podman container stop <name>
```

To remove an image to reduce space or because you need to rebuild the Dockerfile, first it's necessary to remove the container (only after stop them!):  
```shell
podman container ls -a

podman container rm <name>
```

or simply:
```shell
podman container prune
```

And finally, you can remove the image by identifying it and then removing its name:  
```shell
podman image rm <image_name>
```

To stop the machine, run:  
```shell
podman machine stop
```

## Support
In case you need support in your scans, please contact Ralph or Gustavo.  

## Roadmap
[x] Upload to UT object store automatically;  
[ ] Scan periodically and automatically.  

## Contributing
Please feel free to create a branch and make a pull request to improve the automation and documentation. Changes on the `scan.sh` script must be communicated beforehand with Ralph or Gustavo (via e-mail), stating the what and why the changes.  

## Authors and acknowledgment
Show your appreciation to those who have contributed to the project.  

## License
See the `LICENSE` file.  

## Project status
In progress.  
