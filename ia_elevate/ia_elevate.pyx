#! /usr/bin/env python
# cython: language_level=3
# distutils: language=c++

import ast
from contextlib  import ExitStack, contextmanager
from dataclasses import dataclass
import dis
import hashlib
import importlib
import inspect
from io          import StringIO
import logging
import multiprocessing
import os
from pathlib     import Path
import platform
import re
import shlex
import shutil
import socket
import subprocess
from subprocess  import Popen
import sys
import sysconfig
import time
import tomllib
from types       import *
from typing      import *

def is_root()->bool:
    effective_root:bool = (os.geteuid() == 0)
    is_root       :bool = (os.getuid () == 0)
    logging.info('e  root: %s', effective_root, )
    logging.info('is root: %s', is_root, )
    return (effective_root or is_root)

def elevate_via_sudo()->None: # TODO check TTY to avoid hanging
    sudo_path      :str|None  = shutil.which('sudo')
    if not sudo_path:
        logging.info('no sudo')
        return
    venv_executable:str       = sys.executable
    new_argv       :List[str] = get_new_argv(venv_executable)
    new_argv                  = [sudo_path, '-E',] + new_argv
    logging.info(f'venv executable: {venv_executable}')
    logging.info(f'new  argv      : {new_argv}')
    os.execv(sudo_path, new_argv)

def elevate_via_su()->None:
    # TODO
    raise NotImplementedError()

def elevate()->None:
    assert not is_root()
    elevate_via_sudo()
    assert not is_root()
    elevate_via_su()
    assert not is_root()
    raise NotImplementedError()
    #assert is_root()

def elevate_if_necessary()->None:
    if is_root():
        logging.info('already elevated')
        return
    logging.info('elevating privs')
    assert not is_root()
    elevate()
    #assert is_root()

