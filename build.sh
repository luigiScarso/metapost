#!/usr/bin/env bash
#
# Public Domain
#
# new script to build mpost binary
# ----------
# Options:
#       --make      : only make, no make distclean; configure
#       --parallel  : make -j 4 -l 4.0
#       --nostrip   : do not strip binary
#       --mingw     : crosscompile for mingw32 from linux
#       --mingw64   : crosscompile for mingw64 from linux
      

# try to find gnu make; we may need it
MAKE=make;
if make -v 2>&1| grep "GNU Make" >/dev/null
then 
  echo "Your make is a GNU-make; I will use that"
elif gmake -v >/dev/null 2>&1
then
  MAKE=gmake;
  export MAKE;
  echo "You have a GNU-make installed as gmake; I will use that"
else
  echo "I can't find a GNU-make; I'll try to use make and hope that works." 
  echo "If it doesn't, please install GNU-make."
fi

ONLY_MAKE=FALSE
STRIP_MPOST=TRUE
MINGWCROSS=FALSE
MINGWCROSS64=FALSE
PPCCROSS=FALSE
JOBS_IF_PARALLEL=4
MAX_LOAD_IF_PARALLEL=4.0
BUILDTAG=

while [ "$1" != "" ] ; do
  if [ "$1" = "--make" ] ;
  then ONLY_MAKE=TRUE ;
  elif [ "$1" = "--nostrip" ] ;
  then STRIP_MPOST=FALSE ;
  elif [ "$1" = "--mingw" ] ;
  then MINGWCROSS=TRUE ;
  elif [ "$1" = "--mingw64" ] ;
  then MINGWCROSS64=TRUE ;
  elif [ "$1" = "--ppc" ] ;
  then PPCCROSS=TRUE ;
  elif [ "$1" = "--parallel" ] ;
  then MAKE="$MAKE -j $JOBS_IF_PARALLEL -l $MAX_LOAD_IF_PARALLEL" ;
  elif [[ "$1" == --buildtag=* ]] ;
  then BUILDTAG="$1"
  fi ;
  shift ;
done

#
STRIP=strip
MPOSTEXE=mpost

if [ `uname` = "Darwin" ] ; 
then
   export MACOSX_DEPLOYMENT_TARGET=10.5
fi;

B=build
if [ "x$BUILDTAG" != "x" ]
then
  B="${BUILDTAG#--buildtag=}"
fi
CONFHOST=

if [ "$MINGWCROSS" = "TRUE" ]
then
  B=build-windows
  STRIP=i586-mingw32msvc-strip
  MPOSTEXE=mpost.exe
  CONFHOST="--host=i586-mingw32msvc --build=i586-linux-gnu "
fi

if [ "$MINGWCROSS64" = "TRUE" ]
then
  B=build-windows64
  STRIP=x86_64-w64-mingw32-strip
  MPOSTEXE=mpost.exe
  CONFHOST="--host=x86_64-w64-mingw32 --build=x86_64-unknown-linux-gnu"
fi



if [ "$PPCCROSS" = "TRUE" ]
then
  B=ppc
  CFLAGS="-arch ppc $CFLAGS"
  XCFLAGS="-arch ppc $XCFLAGS"
  CXXFLAGS="-arch ppc $CXXFLAGS"
  LDFLAGS="-arch ppc $LDFLAGS" 
  export CFLAGS CXXFLAGS LDFLAGS XCFLAGS  
fi

case `uname` in
  MINGW32*    ) MPOSTEXE=mpost.exe ;;
  CYGWIN*    ) MPOSTEXE=mpost.exe ;;
esac

# ----------
# clean up, if needed
if [ -r "$B"/Makefile -a $ONLY_MAKE = "FALSE" ]
then
  rm -rf "$B"
elif [ ! -r "$B"/Makefile ]
then
    ONLY_MAKE=FALSE
fi
if [ ! -r "$B" ]
then
  mkdir "$B"
fi
#
cd "$B"
 

##    --disable-largefile \

if [ "$ONLY_MAKE" = "FALSE" ]
then
../source/configure  $CONFHOST \
    --disable-all-pkgs \
    --disable-shared    \
    --disable-ptex --disable-ptex-synctex --disable-uptex --disable-uptex-synctex --disable-euptex --disable-euptex-synctex \
    --disable-native-texlive-build \
    --disable-aleph --disable-hitex --disable-pdftex \
    --disable-luajittex  --disable-luatex --disable-luajittex --disable-luahbtex  --disable-luajithbtex  \
    --disable-mf --disable-mf-nowin \
    --disable-mflua --disable-mflua-nowin --disable-mfluajit --disable-mfluajit-nowin \
    --disable-pmp  --disable-texprof  --disable-upmp --disable-xetex --disable-xetex-synctex \
    --disable-synctex \
    --disable-web-progs \
    --enable-mp \
    --enable-web2c \
    --enable-compiler-warnings=max \
    --without-system-potrace \
    --without-system-luajit \
    --without-system-harfbuzz \
    --without-system-cairo \
    --without-system-libpng \
    --without-ptex --without-uptex --without-euptex \
    --without-system-ptexenc \
    --without-system-kpathsea \
    --without-system-xpdf \
    --without-system-freetype \
    --without-system-freetype2 \
    --without-system-gd \
    --without-system-teckit \
    --without-system-t1lib \
    --without-system-icu \
    --without-system-graphite \
    --without-system-zziplib \
    --without-mf-x-toolkit --without-x \
    || exit 1 
fi


##    --without-system-zlib no, poopler conflicts
$MAKE 
(cd texk/web2c; $MAKE $MPOSTEXE )

# go back
cd ..

if [ "$STRIP_MPOST" = "TRUE" ] ;
then
  $STRIP "$B"/texk/web2c/$MPOSTEXE
else
  echo "mpost binary not stripped"
fi

# show the results
ls -l "$B"/texk/web2c/$MPOSTEXE
 
