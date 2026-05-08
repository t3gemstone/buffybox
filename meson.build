project('buffybox', 'c',
    version: '3.3.0',
    default_options: ['warning_level=3', 'b_ndebug=if-release'],
    meson_version: '>= 0.59.0'
)

add_project_arguments(
    '-DPROJECT_VERSION="@0@"'.format(meson.project_version()),
    '-DLV_BIG_ENDIAN_SYSTEM=' + (host_machine.endian() == 'big'? '1' : '0'),
    language: 'c'
)

depinih      = dependency('inih')
deplibinput  = dependency('libinput')
deplibudev   = dependency('libudev')
depxkbcommon = dependency('xkbcommon') # For unl0kr only

if get_option('man')
    depscdoc = dependency('scdoc', native: true)
endif

common_include_dirs = include_directories('.')

shared_sources = files(
    'shared/cursor/cursor.c',
    'shared/fonts/font_32.c',
    'shared/config.c',
    'shared/indev.c',
    'shared/log.c',
    'shared/theme.c',
    'shared/themes.c'
)

squeek2lvgl_sources = files(
    'squeek2lvgl/sq2lv.c'
)

lvgl_sources = files(
    run_command('find-lvgl-sources.sh', 'lvgl', check: true).stdout().strip().split('\n')
)

common_dependencies = [
    depinih,
    deplibinput,
    deplibudev
]

subdir('unl0kr')
subdir('buffyboard')

if get_option('man')
    subdir('man')
endif

bash = find_program('bash', required: true)
dpkg_prog = find_program('dpkg', required: false)
if dpkg_prog.found()
    dpkg_arch = run_command(dpkg_prog, '--print-architecture').stdout().strip()
else
    dpkg_arch = host_machine.cpu_family()
endif

package_name = 'buffybox_' + meson.project_version() + '_' + dpkg_arch + '.deb'

custom_target('deb_package',
    output : package_name,
    command : [bash, meson.project_source_root() / 'scripts' / 'make-deb.sh', meson.current_build_dir(), meson.current_build_dir() / package_name],
    build_by_default : false,
    build_always_stale : true,
)
