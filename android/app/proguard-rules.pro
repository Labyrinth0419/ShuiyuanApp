# WorkManager 启动时，Room 通过反射调用这个无参构造方法。
-keep class androidx.work.impl.WorkDatabase_Impl {
    public <init>();
}
