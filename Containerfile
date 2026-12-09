FROM registry.cloud.college.ucsb.edu/ucsb/rstudio-base:latest

LABEL maintainer="LSIT Systems <lsitops@ucsb.edu>"

USER root

RUN apt update -qq && \
    apt install libgdal-dev libproj-dev libgeos-dev libudunits2-dev libnode-dev libcairo2-dev libnetcdf-dev -y && \
    apt install libglu1-mesa-dev freeglut3-dev mesa-common-dev -y && \
    apt-get clean

RUN mamba install -y -c conda-forge expat libgdal r-sf udunits2 && \
    mamba clean -afy && \
    /usr/local/bin/fix-permissions "${CONDA_DIR}" || true

RUN R -e "install.packages(c('ncdf4', 'anytime', 'berryFunctions', 'babynames', 'broom', 'devtools','fixest', 'flextable', 'ggplot2', 'ggrepel', 'ggthemes', 'gt', 'haven','here', 'httr', 'janitor', 'kableExtra', 'knitr', 'lmtest', 'lubridate','maps', 'modelsummary', 'nycflights13', 'pacman', 'pillar', 'png','proftools', 'quantmod', 'readxl', 'rvest', 'sandwich', 'scales','stargazer', 'tidyverse', 'titanic', 'usethis', 'usmap', 'viridis','freshr', 'lucid'), repos = 'https://cloud.r-project.org/', Ncpus = parallel::detectCores())"

RUN Rscript -e 'pak::pak("dmi3kno/polite")'

# Copy in homebrewed packages and install them. 
COPY ./*.tar.gz ./
RUN R -e "install.packages(c('recessionShadingPackage2023.tar.gz', 'UCSB.ECON.145.tar.gz'), repos = NULL, type='source')"

# Enable Copilot for RStudio
RUN echo "copilot-enabled=1" >> /etc/rstudio/rsession.conf

USER $NB_USER

