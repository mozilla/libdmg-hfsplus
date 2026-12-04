Make sure we have a fresh build:

  $ export BUILDDIR=$TESTDIR/../build
  $ cd $BUILDDIR
  $ make 2> /dev/null >/dev/null

Prepare top-level paths:
  $ cd $CRAMTMP
  $ export OUTPUT=addall_sorted_order_output
  $ export STAGEDIR=addall_sorted_order_stagedir
  $ mkdir $OUTPUT
  $ mkdir $STAGEDIR

Construct inputs, creating entries in a non-sorted order.  The order
readdir() returns them in depends on the host filesystem; addall should
not care, and walk them in byte-wise name order:

  $ for name in zeta mid Beta alpha 10 2 _under omega Zulu; do
  >   echo "$name" > $STAGEDIR/$name
  > done
  $ mkdir $STAGEDIR/subdir
  $ for name in y c x b a; do
  >   echo "$name" > $STAGEDIR/subdir/$name
  > done
  $ mkdir $STAGEDIR/Adir

  $ cp $TESTDIR/empty.hfs $OUTPUT/sorted.hfs
  $ $BUILDDIR/hfs/hfsplus $OUTPUT/sorted.hfs addall $STAGEDIR | grep -E '^(file|folder):'
  file: /10
  file: /2
  folder: /Adir
  file: /Beta
  file: /Zulu
  file: /_under
  file: /alpha
  file: /mid
  file: /omega
  folder: /subdir
  file: /subdir/a
  file: /subdir/b
  file: /subdir/c
  file: /subdir/x
  file: /subdir/y
  file: /zeta

The same content created in the reverse order gives the same walk order:

  $ export STAGEDIR2=addall_sorted_order_stagedir2
  $ mkdir $STAGEDIR2
  $ mkdir $STAGEDIR2/Adir
  $ mkdir $STAGEDIR2/subdir
  $ for name in a b x c y; do
  >   echo "$name" > $STAGEDIR2/subdir/$name
  > done
  $ for name in Zulu omega _under 2 10 alpha Beta mid zeta; do
  >   echo "$name" > $STAGEDIR2/$name
  > done
  $ cp $TESTDIR/empty.hfs $OUTPUT/sorted2.hfs
  $ cp $TESTDIR/empty.hfs $OUTPUT/sorted.hfs
  $ $BUILDDIR/hfs/hfsplus $OUTPUT/sorted.hfs addall $STAGEDIR | grep -E '^(file|folder):' > $OUTPUT/order1
  $ $BUILDDIR/hfs/hfsplus $OUTPUT/sorted2.hfs addall $STAGEDIR2 | grep -E '^(file|folder):' > $OUTPUT/order2
  $ diff $OUTPUT/order1 $OUTPUT/order2

Contents survive a round trip:

  $ mkdir $OUTPUT/extracted
  $ $BUILDDIR/hfs/hfsplus $OUTPUT/sorted2.hfs extractall / $OUTPUT/extracted > /dev/null
  $ diff -r $STAGEDIR $OUTPUT/extracted
