import bpy,os,sys,shutil
def boot():
    ext=bpy.utils.user_resource('EXTENSIONS',path='user_default',create=True)
    d=os.path.join(ext,'mpfb')
    if not os.path.exists(d): os.symlink('/home/user/makehumancommunity/mpfb2/src/mpfb',d)
    r=bpy.ops.preferences.addon_enable(module='bl_ext.user_default.mpfb')
    return r
if __name__=='__main__':
    print(bpy.utils.user_resource('EXTENSIONS')); print(boot())
    import importlib
    from bl_ext.user_default.mpfb.services.locationservice import LocationService as L
    print(L.get_user_data())
