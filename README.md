# Docker Tags

[![Docker Cloud build status](https://img.shields.io/docker/cloud/build/genzouw/docker-tags?style=for-the-badge)](https://hub.docker.com/r/genzouw/docker-tags/)
[![Docker Pulls](https://img.shields.io/docker/pulls/genzouw/docker-tags.svg?style=for-the-badge)](https://hub.docker.com/r/genzouw/docker-tags/)
[![Docker Cloud Automated build](https://img.shields.io/docker/cloud/automated/genzouw/docker-tags.svg?style=for-the-badge)](https://hub.docker.com/r/genzouw/docker-tags/)

[![dockeri.co](https://dockeri.co/image/genzouw/docker-tags)](https://hub.docker.com/r/genzouw/docker-tags)

## Description

This docker image print docker image tags that you choice.

* https://hub.docker.com/r/genzouw/docker-tags

## Requirements

* Docker

## Dependencies

**None**

## Usage

*If possible, it is recommended to set the following aliases in startup scripts such as `.bashrc` or `.zshrc`.*

```bash
# For Bash
echo 'alias docker-tags="docker run --rm genzouw/docker-tags"' >> ~/.bashrc
echo 'alias dtags="docker run --rm genzouw/docker-tags"' >> ~/.bashrc

# For Zsh
echo 'alias docker-tags="docker run --rm genzouw/docker-tags"' >> ~/.zshrc
echo 'alias dtags="docker run --rm genzouw/docker-tags"' >> ~/.zshrc
```

Let's use it immediately.

```bash
# Print tags for official image.
## The paging condition is 5 pages by default.
$ docker run --rm genzouw/docker-tags library/mysql
TAG                           SIZE      UPDATED
-----                        -----      -----
latest                   291955609      2026-12-22T05:03:45.998873Z
oraclelinux9             291955609      2026-12-22T05:03:55.580534Z
oracle                   291955609      2026-12-22T05:03:53.628168Z
lts-oraclelinux9         263007670      2026-12-22T05:03:51.714989Z
lts-oracle               263007670      2026-12-22T05:03:49.836648Z
...

# For official images, "library /" can be omitted.
$ docker run --rm genzouw/docker-tags mysql
TAG                           SIZE      UPDATED
-----                        -----      -----
latest                   291955609      2026-12-22T05:03:45.998873Z
oraclelinux9             291955609      2026-12-22T05:03:55.580534Z
oracle                   291955609      2026-12-22T05:03:53.628168Z
lts-oraclelinux9         263007670      2026-12-22T05:03:51.714989Z
lts-oracle               263007670      2026-12-22T05:03:49.836648Z
...

# Print tags for unofficial image
$ docker run --rm genzouw/docker-tags kafkamanager/kafka-manager
TAG                           SIZE      UPDATED
-----                        -----      -----
latest                   285415035      2020-03-13T16:48:48.873795Z
3.0.0.4                  285415035      2020-03-13T16:48:37.308584Z
2.0.0.2                  271684093      2019-04-12T15:19:11.133077Z
2.0.0.0-beta             271250505      2019-04-05T17:29:32.041522Z
1.3.3.23                 246153179      2019-03-14T17:14:52.101285Z
...

# To output all tags, add the "-a" option. This will take some time.
$ docker run --rm genzouw/docker-tags -a mysql

# To output the specified number of pages, add the "-p" option.
$ docker run --rm genzouw/docker-tags -p 8 mysql
```

## License

This software is released under the MIT License, see LICENSE.

## Author Information

[genzouw](https://genzouw.com)

* Twitter   : @genzouw ( https://twitter.com/genzouw )
* Facebook  : genzouw ( https://www.facebook.com/genzouw )
* LinkedIn  : genzouw ( https://www.linkedin.com/in/genzouw/ )
* Gmail     : genzouw@gmail.com
